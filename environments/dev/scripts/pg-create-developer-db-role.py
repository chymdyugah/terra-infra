import json
import boto3
import psycopg2

# db_host = input("Enter the RDS endpoint (e.g., test-db.c14o6we8ahf6.us-east-1.rds.amazonaws.com): ")
# db_port = 5432
# db_user = "postgres"
# db_name = input("Enter the database name (e.g., test): ")
# password = input("Enter the password for the 'postgres' DB user: ")
ROLE_NAME = "app_developer_role"
GROUP_NAME = "RDSAuthGroup"

def role_exists(role, cur):
    cur.execute(
        "SELECT 1 FROM pg_roles WHERE rolname = %s",
        (role,)
    )
    return cur.fetchone() is not None

def create_role(role, cur):
    print(f"Creating role {role}")
    # cur.execute(f'CREATE ROLE "{role}";')
    cur.execute(f'GRANT pg_write_all_data TO "{role}";')
    cur.execute(f'GRANT pg_read_all_data TO "{role}";')

def user_exists(username, cur):
    cur.execute(
        "SELECT 1 FROM pg_roles WHERE rolname = %s",
        (username,)
    )
    return cur.fetchone() is not None

def create_user(username, cur):
    print(f"Creating user {username}")
    cur.execute(f'CREATE USER "{username}" WITH LOGIN;')

def grant_role(role, username, cur):
    print(f"Ensuring {username} is member of {role}")
    cur.execute(f'GRANT rds_iam TO "{username}";')
    cur.execute(f'GRANT app_developer_role TO "{username}";')



def get_iam_group_users(group_name):
    iam = boto3.client('iam')
    response = iam.get_group(GroupName=group_name)
    return [user['UserName'] for user in response['Users']]

def get_db_credentials():
    client = boto3.client('secretsmanager')
    # Construct the secret name based on your naming convention
    secret_name = f"chymdy-rds-secret"
    
    try:
        response = client.get_secret_value(SecretId=secret_name)
        secret_string = json.loads(response['SecretString'])
        return secret_string
    except Exception as e:
        print(f"Error fetching secret: {e}")
        return None


try:
    rds = boto3.client('rds')
    users = get_iam_group_users(GROUP_NAME)
    sec = get_db_credentials()
    dbs = rds.describe_db_instances()
    for db in dbs['DBInstances']:
        engine = db['Engine']
        identifier = db['DBInstanceIdentifier']
        
        # Only process DBs that are not read replicas (i.e., they have no ReadReplicaSourceDBInstanceIdentifier)
        if not db.get('ReadReplicaSourceDBInstanceIdentifier') in [None, ''] or engine != 'postgres':
            continue

        print("DBNAME:", db.get('DBName') or sec[identifier]['name'])
        print(f"Syncing {engine} database: {identifier}")
        dbname = db.get('DBName') or sec[identifier]['name'] # Fallback to secret if DBName is not directly available
        
        conn = psycopg2.connect(
            host=db['Endpoint']['Address'],
            port=db['Endpoint']['Port'],
            database=dbname,
            user='postgres',
            password=sec[identifier]['password'],
            sslmode='require'  # Crucial: IAM requires SSL
        )
        print("Successfully connected")
        with conn.cursor() as cur:
            try:
                # Create a new role for the developer
                # if not role_exists(ROLE_NAME, cur):
                create_role(ROLE_NAME, cur)
                # cur.execute("CREATE ROLE app_developer_role;")
                # cur.execute("GRANT pg_write_all_data TO app_developer_role;")
                # cur.execute("GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO app_developer_role;")
                # cur.execute("GRANT app_developer_role TO chymdy;")
                conn.commit()
            except Exception as e:
                print(f"Error creating role: {e}")
                conn.rollback()
            
            for user in users:
                try:
                    # Create user if not exists and grant roles
                    #   cur.execute(f'CREATE USER "{user}" WITH LOGIN;')
                    #   cur.execute(f'GRANT rds_iam TO "{user}";')
                    #   cur.execute(f'GRANT app_developer_role TO "{user}";')
                    if not user_exists(user, cur):
                        create_user(user, cur)
                    else:
                        print(f"User {user} already exists")
                    
                    grant_role(ROLE_NAME, user, cur)
                    print(f"Successfully provisioned {user}")
                except Exception as e:
                    print(f"Error provisioning {user}: {e}")
                    conn.rollback()
                else:
                    conn.commit()
except Exception as e:
    print(f"Connection failed: {e}")
