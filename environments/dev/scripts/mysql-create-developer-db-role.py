import pymysql
import mysql.connector

db_host = input("Enter the RDS endpoint (e.g., test-db.c14o6we8ahf6.us-east-1.rds.amazonaws.com): ")
db_port = 3306
db_user = input("DB user name: ")
db_name = input("Enter the database name (e.g., test): ")
password = input("Enter the password for the admin DB user: ")
ROLE_NAME = "app_developer_role"

users = [
    "abiola",
    "adedeji",
    "chymdy",
    "jennifer",
    "joachim",
    "john",
    "lolade",
    "tomisin",
    "oluwapelumi",
    "samuel",
    "timmy",
    "korede"
]

def create_role_if_not_exists(role, cur):
    print(f"Ensuring role exists: {role}")
    cur.execute(f"CREATE ROLE IF NOT EXISTS `{role}`")

def create_user_if_not_exists(username, cur):
    print(f"Ensuring user exists: {username}")
    cur.execute(
        f"""
        CREATE USER IF NOT EXISTS '{username}'@'%' IDENTIFIED WITH AWSAuthenticationPlugin AS 'RDS';
        """
    )

def grant_role_to_user(role, username, cur):
    print(f"Ensuring {username} has role {role}")
    cur.execute(
        f"GRANT `{role}` TO `{username}`@'%'"
    )

def grant_db_privileges_to_role(role, db_name, cur):
    print(f"Granting DB privileges on {db_name} to role {role}")
    cur.execute(
        f"""
        GRANT SELECT, INSERT, UPDATE, DELETE, ALTER, DROP ON `{db_name}`.* 
        TO `{role}`
        """
    )

def set_default_role_for_user(role, username, cur):
    print(f"Setting default role for {username} to {role}")
    cur.execute(
        f"""
        SET DEFAULT ROLE `{role}` TO `{username}`@`%`
        """
    )

try:
    conn = mysql.connector.connect(
        host=db_host,
        port=db_port,
        database=db_name,
        user=db_user,
        password=password,
        charset='utf8mb4',
        # cursorclass=pymysql.cursors.DictCursor
    )
    print("Successfully connected")
    with conn.cursor() as cur:
        try:
            # Create a new role for the developer
            # cur.execute(f"CREATE ROLE '{ROLE_NAME}';")
            # cur.execute(f"GRANT SELECT, INSERT, UPDATE, DELETE ON {db_name}.* TO '{ROLE_NAME}';")

            create_role_if_not_exists(ROLE_NAME, cur)
            grant_db_privileges_to_role(ROLE_NAME, db_name, cur)
            conn.commit()
        except Exception as e:
            print(f"Error creating role: {e}")
            conn.rollback()
        
        for user in users:
          try:
                # 1. Create user with RDS IAM Authentication plugin
                # In MySQL, we use 'user'@'%' format
                # create_user_sql = f"CREATE USER IF NOT EXISTS '{user}'@'%' IDENTIFIED WITH AWSAuthenticationPlugin AS 'RDS';"
                # cur.execute(create_user_sql)
                create_user_if_not_exists(user, cur)
                
                # 2. Grant the application role
                # grant_role_sql = f"GRANT 'app_developer_role' TO '{user}'@'%';"
                # cur.execute(grant_role_sql)
                grant_role_to_user(ROLE_NAME, user, cur)
                
                # 3. SET DEFAULT ROLE (CRITICAL: without this, the user has 0 privileges on login)
                # set_default_sql = f"SET DEFAULT ROLE '{ROLE_NAME}' TO '{user}'@'%';"
                # cur.execute(set_default_sql)
                set_default_role_for_user(ROLE_NAME, user, cur)
                
                print(f"✅ Successfully provisioned {user}")
                conn.commit()
          except Exception as e:
              print(f"Error provisioning {user}: {e}")
              conn.rollback()
    
    conn.close()     
          
except Exception as e:
    print(f"Connection failed: {e}")

    
