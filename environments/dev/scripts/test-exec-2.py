import argparse
import boto3
import getpass
import questionary
import sys


def get_rds_instances(session, region):
    rds = session.client('rds', region_name=region)
    paginator = rds.get_paginator('describe_db_instances')

    # We create a list of 'Choices' for the menu
    # Each choice has a 'name' (what they see) and a 'value' (the actual data)
    db_options = []
    for page in paginator.paginate():
        for db in page['DBInstances']:
            name = f"{db['DBInstanceIdentifier']} ({db['Engine']})"
            db_options.append({
                "name": name,
                "value": {
                    "host": db['Endpoint']['Address'],
                    "port": db['Endpoint']['Port'],
                    "engine": db['Engine']
                }
            })
    return db_options


def get_mfa_arn(session):
    iam = session.client('iam')
    paginator = iam.get_paginator('list_mfa_devices')
    mfa_devices = [
        device
        for page in paginator.paginate()
        for device in page['MFADevices']
    ]
    if not mfa_devices:
        raise RuntimeError("No MFA devices found for this user.")

    # If there's only one MFA device, use it
    if len(mfa_devices) == 1:
        return mfa_devices[0]['SerialNumber']

    # If there are multiple, let the user select
    options = [device['SerialNumber'] for device in mfa_devices]
    selected_arn = questionary.select(
        "Select your MFA device:",
        choices=options
    ).ask()

    if not selected_arn:
        raise KeyboardInterrupt
    return selected_arn


def main():
    print("--- RDS IAM Token Generator ---")
    parser = argparse.ArgumentParser(description="Generate RDS IAM Auth Token")
    parser.add_argument("--region", default="us-east-1", help="AWS Region")
    parser.add_argument(
        "--profile",
        help="AWS shared-config profile to use (defaults to Boto3's standard selection)",
    )
    args = parser.parse_args()

    aws_session = (
        boto3.Session(profile_name=args.profile, region_name=args.region)
        if args.profile
        else boto3.Session(region_name=args.region)
    )

    # 1. Get MFA-Validated Credentials ---
    mfa_serial_arn = get_mfa_arn(aws_session)
    mfa_token = getpass.getpass("Enter your 6-digit MFA code: ")

    sts = aws_session.client('sts', region_name=args.region)
    response = sts.get_session_token(
        SerialNumber=mfa_serial_arn,
        TokenCode=mfa_token
    )
    temp_creds = response['Credentials']
    mfa_session = boto3.Session(
        aws_access_key_id=temp_creds['AccessKeyId'],
        aws_secret_access_key=temp_creds['SecretAccessKey'],
        aws_session_token=temp_creds['SessionToken'],
        region_name=args.region,
    )

    # 2. Fetch DBs
    options = get_rds_instances(mfa_session, args.region)
    if not options:
        print("No RDS instances found in this region.")
        return

    # 3. Let the user select via Arrow Keys
    selected_db = questionary.select(
        "Which database do you need a token for?",
        choices=options
    ).ask()

    if not selected_db:
        sys.exit(0)

    # 4. pick the username using boto3
    iam = mfa_session.client('iam')
    db_user = iam.get_user()['User']['UserName']
    print(f"Using IAM User: {db_user}")
    # db_user = questionary.select("Select your Database Username:", choices=user_names).ask()

    # 5. Generate the Token
    rds_client = mfa_session.client('rds', region_name=args.region)
    token = rds_client.generate_db_auth_token(
        DBHostname=selected_db['host'],
        Port=selected_db['port'],
        DBUsername=db_user,
        Region=args.region,
    )

    print("\n--- YOUR TOKEN ---")
    print(token)
    print("------------------")

if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print("\nCancelled.", file=sys.stderr)
        sys.exit(130)
    except Exception as e:
        print("EXCEPTION:", str(e), file=sys.stderr)
        sys.exit(1)
