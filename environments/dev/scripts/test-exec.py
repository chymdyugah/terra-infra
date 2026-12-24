import boto3
import argparse
import sys

def generate_token(rds_host, port, region, user):
    client = boto3.client('rds', region_name=region)
    token = client.generate_db_auth_token(
        DBHostname=rds_host,
        Port=port,
        DBUsername=user
    )
    return token

def main():
    parser = argparse.ArgumentParser(description="Generate RDS IAM Auth Token")
    parser.add_argument("--host", required=True, help="RDS Endpoint")
    parser.add_argument("--port", type=int, default=3306, help="3306 for MySQL, 5432 for Postgres")
    parser.add_argument("--user", required=True, help="Database username")
    parser.add_argument("--region", default="us-east-1", help="AWS Region")

    args = parser.parse_args()
    
    try:
        token = generate_token(args.host, args.port, args.region, args.user)
        # Use sys.stdout.write to avoid trailing newlines if they want to pipe it
        sys.stdout.write(token)
    except Exception as e:
        sys.stderr.write(f"Error: {str(e)}\n")
        sys.exit(1)

if __name__ == "__main__":
    main()