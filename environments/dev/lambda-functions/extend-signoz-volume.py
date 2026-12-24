"""Expand the production SigNoz root EBS volume after a disk alarm.

This Lambda is intended to receive CloudWatch Alarm State Change events from
EventBridge. It discovers the instance's root EBS volume and starts the AWS
managed AWS-ExtendEbsVolume Systems Manager Automation runbook, which grows
both the EBS volume and its Linux filesystem.
"""

import logging
import os
import uuid
from typing import Any

import boto3


LOGGER = logging.getLogger()
LOGGER.setLevel(logging.INFO)

ec2 = boto3.client("ec2")
ssm = boto3.client("ssm")


def required_environment(name: str) -> str:
    value = os.environ.get(name, "").strip()
    if not value:
        raise ValueError(f"Required environment variable {name} is not set")
    return value


def positive_integer_environment(name: str, default: int) -> int:
    raw_value = os.environ.get(name, str(default))
    try:
        value = int(raw_value)
    except ValueError as error:
        raise ValueError(f"{name} must be an integer") from error

    if value <= 0:
        raise ValueError(f"{name} must be greater than zero")
    return value


def alarm_data(event: dict[str, Any]) -> dict[str, Any]:
    """Return alarm data from a direct CloudWatch or EventBridge invocation."""
    if event.get("source") != "aws.cloudwatch":
        raise ValueError("Event source must be aws.cloudwatch")

    if isinstance(event.get("alarmData"), dict):
        return event["alarmData"]

    if event.get("detail-type") == "CloudWatch Alarm State Change" and isinstance(
        event.get("detail"), dict
    ):
        return event["detail"]

    raise ValueError("Event is not a supported CloudWatch alarm notification")


def instance_id_from_alarm(event: dict[str, Any]) -> str:
    data = alarm_data(event)
    alarm_state = data.get("state", {}).get("value")

    if alarm_state != "ALARM":
        raise ValueError(f"Alarm state must be ALARM, received {alarm_state!r}")

    instance_ids: set[str] = set()
    metrics = data.get("configuration", {}).get("metrics", [])
    for metric_query in metrics:
        metric = metric_query.get("metricStat", {}).get("metric", {})
        if (
            metric.get("namespace") == "CWAgent"
            and metric.get("name") == "disk_used_percent"
        ):
            instance_id = metric.get("dimensions", {}).get("InstanceId")
            if isinstance(instance_id, str) and instance_id:
                instance_ids.add(instance_id)

    if len(instance_ids) != 1:
        raise ValueError(
            "Expected exactly one InstanceId from a CWAgent disk_used_percent "
            f"metric, received {sorted(instance_ids)!r}"
        )

    return instance_ids.pop()


def get_root_volume(instance_id: str) -> tuple[str, int]:
    response = ec2.describe_instances(InstanceIds=[instance_id])
    reservations = response.get("Reservations", [])
    instances = [
        instance
        for reservation in reservations
        for instance in reservation.get("Instances", [])
    ]
    if len(instances) != 1:
        raise RuntimeError(f"Expected one EC2 instance for {instance_id}")

    instance = instances[0]
    root_device_name = instance.get("RootDeviceName")
    root_mappings = [
        mapping
        for mapping in instance.get("BlockDeviceMappings", [])
        if mapping.get("DeviceName") == root_device_name and mapping.get("Ebs")
    ]
    if len(root_mappings) != 1:
        raise RuntimeError(f"Could not resolve the root EBS volume for {instance_id}")

    volume_id = root_mappings[0]["Ebs"]["VolumeId"]
    volume_response = ec2.describe_volumes(VolumeIds=[volume_id])
    volumes = volume_response.get("Volumes", [])
    if len(volumes) != 1:
        raise RuntimeError(f"Could not describe root volume {volume_id}")

    return volume_id, int(volumes[0]["Size"])


def require_online_managed_instance(instance_id: str) -> None:
    response = ssm.describe_instance_information(
        Filters=[{"Key": "InstanceIds", "Values": [instance_id]}]
    )
    instances = response.get("InstanceInformationList", [])
    if not instances or instances[0].get("PingStatus") != "Online":
        raise RuntimeError(f"Instance {instance_id} is not online in Systems Manager")


def volume_modification_in_progress(volume_id: str) -> bool:
    response = ec2.describe_volumes_modifications(VolumeIds=[volume_id])
    return any(
        modification.get("ModificationState") in {"modifying", "optimizing"}
        for modification in response.get("VolumesModifications", [])
    )


def automation_client_token(event: dict[str, Any]) -> str:
    return str(uuid.uuid4())


def lambda_handler(event: dict[str, Any], context: Any) -> dict[str, Any]:
    del context

    automation_role_arn = required_environment("AUTOMATION_ROLE_ARN")
    mount_point = os.environ.get("MOUNT_POINT", "/").strip() or "/"
    growth_gib = positive_integer_environment("GROWTH_GIB", 50)
    maximum_size_gib = positive_integer_environment("MAX_SIZE_GIB", 1024)
    instance_id = instance_id_from_alarm(event)
    require_online_managed_instance(instance_id)
    volume_id, current_size_gib = get_root_volume(instance_id)

    if current_size_gib >= maximum_size_gib:
        LOGGER.error(
            "Volume is already at or above the configured maximum",
            extra={
                "instance_id": instance_id,
                "volume_id": volume_id,
                "current_size_gib": current_size_gib,
                "maximum_size_gib": maximum_size_gib,
            },
        )
        raise RuntimeError(
            f"Volume {volume_id} is already {current_size_gib} GiB; "
            f"maximum is {maximum_size_gib} GiB"
        )

    if volume_modification_in_progress(volume_id):
        LOGGER.info(
            "Skipping because an EBS modification is already in progress",
            extra={"instance_id": instance_id, "volume_id": volume_id},
        )
        return {
            "status": "skipped",
            "reason": "volume-modification-in-progress",
            "instance_id": instance_id,
            "volume_id": volume_id,
        }

    target_size_gib = min(current_size_gib + growth_gib, maximum_size_gib)
    response = ssm.start_automation_execution(
        DocumentName="AWS-ExtendEbsVolume",
        ClientToken=automation_client_token(event),
        Parameters={
            "AutomationAssumeRole": [automation_role_arn],
            "InstanceId": [instance_id],
            "VolumeId": [volume_id],
            "SizeGib": [str(target_size_gib)],
            "MountPoint": [mount_point],
        },
    )

    execution_id = response["AutomationExecutionId"]
    LOGGER.info(
        "Started SigNoz volume expansion",
        extra={
            "automation_execution_id": execution_id,
            "instance_id": instance_id,
            "volume_id": volume_id,
            "previous_size_gib": current_size_gib,
            "target_size_gib": target_size_gib,
        },
    )

    return {
        "status": "started",
        "automation_execution_id": execution_id,
        "instance_id": instance_id,
        "volume_id": volume_id,
        "previous_size_gib": current_size_gib,
        "target_size_gib": target_size_gib,
    }
