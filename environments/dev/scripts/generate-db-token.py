import argparse
import boto3
import psycopg2
import pymysql
import mysql.connector


parser = argparse.ArgumentParser(description="Generate an RDS IAM authentication token")
parser.add_argument(
    "--profile",
    help="AWS shared-config profile to use (defaults to Boto3's standard selection)",
)
parser.add_argument(
    "--region",
    default="us-east-1",
    help="AWS region containing the RDS instance (default: us-east-1)",
)
args = parser.parse_args()

region = args.region
aws_session = boto3.Session(profile_name=args.profile) if args.profile else boto3.Session()

print(f"Using AWS profile: {aws_session.profile_name or 'default credential chain'}")
db_host = input("Enter the RDS endpoint (e.g., test-db.c14o6we8ahf6.us-east-1.rds.amazonaws.com): ")
db_port = int(input("Enter the RDS port (e.g., 5432): "))
db_user = input("DB user name: ")
db_name = input("Enter the database name (e.g., test): ")


# mfa_serial_arn = "arn:aws:iam::851725227454:mfa/chymdy" 
mfa_serial_arn = input(
    "Enter the ARN of your MFA device, or press Enter to use the selected "
    "profile credentials directly: "
).strip()

# --- 2. Optionally get MFA-validated credentials ---
if mfa_serial_arn:
    mfa_token = input("Enter your 6-digit MFA code: ")

    sts = aws_session.client('sts', region_name=region)
    response = sts.get_session_token(
        SerialNumber=mfa_serial_arn,
        TokenCode=mfa_token
    )

    temp_creds = response['Credentials']

    # --- 3. Create a new session using the MFA credentials ---
    token_session = boto3.Session(
        aws_access_key_id=temp_creds['AccessKeyId'],
        aws_secret_access_key=temp_creds['SecretAccessKey'],
        aws_session_token=temp_creds['SessionToken'],
        region_name=region,
    )
else:
    token_session = aws_session

client = token_session.client('rds', region_name=region)

token = client.generate_db_auth_token(
    DBHostname=db_host,
    Port=db_port,
    DBUsername=db_user,
    Region=region
)
print("Generated IAM auth token:", token)

try:
    conn = psycopg2.connect(
        host=db_host,
        port=db_port,
        database=db_name,
        user=db_user,
        password=token,
        sslmode='require'  # Crucial: IAM requires SSL
    )
    # conn = mysql.connector.connect(
    #     host=db_host,
    #     port=db_port,
    #     database=db_name,
    #     user=db_user,
    #     password=token,
    #     charset='utf8mb4',
    #     # cursorclass=pymysql.cursors.DictCursor,
    #     # ssl={'ssl': {'ca': 'global-bundle.pem'}}  # Ensure you have the RDS CA bundle
    #     ssl_ca='global-bundle.pem'  # Ensure you have the RDS CA bundle
    # )
    print("Successfully connected with IAM token!")
except Exception as e:
    print(f"Connection failed: {e}")
