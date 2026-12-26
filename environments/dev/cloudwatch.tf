resource "aws_cloudwatch_log_group" "test_acl_logs" {
  name              = "aws-waf-logs-${aws_wafv2_web_acl.test_acl.name}"
  retention_in_days = 60
}

resource "aws_cloudwatch_log_group" "delete_event_logs" {
  name              = "/aws/events/delete-events"
  retention_in_days = 60
}


module "cloudwatch_metric-alarm" {
  source  = "terraform-aws-modules/cloudwatch/aws//modules/metric-alarm"
  version = "5.7.2"
  providers = {
    aws = aws.use1
  }

  alarm_name          = "signoz-dev-disk-over-90-percent"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "disk_used_percent"
  threshold           = 90
  statistic           = "Maximum"
  namespace           = "CWAgent"
  period              = 300
  datapoints_to_alarm = 2
  treat_missing_data  = "notBreaching"

  dimensions = {
    InstanceId = module.ubuntu-ec2.id
    path       = "/"
    fstype     = "ext4"
  }
  alarm_actions = [
    module.ec2-volume-lambda.lambda_function_arn
  ]
}

module "ec2-status-check-alarm" {
  source  = "terraform-aws-modules/cloudwatch/aws//modules/metric-alarm"
  version = "5.7.2"
  providers = {
    aws = aws.use1
  }

  alarm_name          = "ec2-status-check"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  threshold           = 1
  metric_query = [
    {
      id          = "q1"
      expression  = <<EOF
      SELECT MAX(StatusCheckFailed) FROM SCHEMA("AWS/EC2", InstanceId) GROUP BY InstanceId ORDER BY MAX() DESC
      EOF
      period      = 60
      return_data = true
    }
  ]

  alarm_actions = [
    module.ec2-status-check-topic.topic_arn,
  ]
}

module "ec2-memory-check-alarm" {
  source  = "terraform-aws-modules/cloudwatch/aws//modules/metric-alarm"
  version = "5.7.2"
  providers = {
    aws = aws.use1
  }

  alarm_name          = "ec2-memory-check"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  threshold           = 85
  metric_query = [
    {
      id          = "q1"
      expression  = <<EOF
      SELECT AVG(mem_used_percent) FROM SCHEMA(CWAgent, InstanceId) GROUP BY InstanceId ORDER BY AVG() DESC
      EOF
      period      = 60
      return_data = true
    }
  ]

  alarm_actions = [
    module.ec2-status-check-topic.topic_arn,
  ]
}

module "ec2-storage-check-alarm" {
  source  = "terraform-aws-modules/cloudwatch/aws//modules/metric-alarm"
  version = "5.7.2"
  providers = {
    aws = aws.use1
  }

  alarm_name          = "ec2-storage-check"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  threshold           = 90
  metric_query = [
    {
      id          = "q1"
      expression  = <<EOF
      SELECT AVG(disk_used_percent) FROM SCHEMA(CWAgent, InstanceId) GROUP BY InstanceId ORDER BY AVG() DESC
      EOF
      period      = 60
      return_data = true
    }
  ]

  alarm_actions = [
    module.ec2-status-check-topic.topic_arn,
  ]
}
