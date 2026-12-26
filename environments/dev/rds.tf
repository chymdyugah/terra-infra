# Provision an RDS instance

module "rds_db_subnet_group_dev" {
  source  = "terraform-aws-modules/rds/aws//modules/db_subnet_group"
  version = "6.13.1"
  providers = {
    aws = aws.use1
  }

  name            = "dev-vpc-public"
  description     = "Public subnets"
  subnet_ids      = module.dev-network.public_subnets
  use_name_prefix = false
}

module "default_vpc_subnet_group" {
  source  = "terraform-aws-modules/rds/aws//modules/db_subnet_group"
  version = "6.13.1"
  providers = {
    aws = aws.use1
  }

  name            = "default-vpc-01b1fa5b2fb2b03d4"
  description     = "Created from the RDS Management Console"
  subnet_ids      = concat(module.dev-network.public_subnets, module.dev-network.private_subnets)
  use_name_prefix = false
}

module "accounts_dbb" {
  source  = "terraform-aws-modules/rds/aws//modules/db_instance"
  version = "6.13.1"
  providers = {
    aws = aws.use1
  }

  identifier                             = "accounts-db"
  engine                                 = "postgres"
  engine_version                         = 17.9
  instance_class                         = "db.t4g.medium"
  port                                   = 1175
  db_subnet_group_name                   = module.rds_db_subnet_group_dev.db_subnet_group_id
  publicly_accessible                    = true
  apply_immediately                      = true
  username                               = "postgres"
  performance_insights_enabled           = true
  db_name                                = "accounts"
  max_allocated_storage                  = 1000
  allocated_storage                      = 20
  storage_type                           = "gp2"
  vpc_security_group_ids                 = [module.chymdy-webflow-sg.security_group_id]
  skip_final_snapshot                    = true
  copy_tags_to_snapshot                  = true
  domain_dns_ips                         = null
  enabled_cloudwatch_logs_exports        = ["postgresql"]
  manage_master_user_password            = true
  parameter_group_name                   = module.postgres17_parameter_group.db_parameter_group_id
  cloudwatch_log_group_retention_in_days = 90
  iam_database_authentication_enabled    = true
  maintenance_window                     = "Mon:00:00-Mon:00:30"
}

module "chymdy-webflow-sg" {
  source = "../../modules/sg"
  providers = {
    aws = aws.use1
  }

  name        = "chymdy-WebAccess"
  vpc_id      = module.dev-network.vpc_id
  description = "Accessfrom web services"

  sg_ingress_rules = {
    all = {
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }

}

module "postgres17_parameter_group" {
  source  = "terraform-aws-modules/rds/aws//modules/db_parameter_group"
  version = "7.1.0"
  providers = {
    aws = aws.use1
  }

  name        = "postgres-17-parameter-group"
  family      = "postgres17"
  description = "Custom parameter group for Postgres 17"
  parameters = [
    {
      name         = "shared_preload_libraries"
      value        = "pg_stat_statements,pg_tle,pgaudit"
      apply_method = "pending-reboot"
    },
    {
      name  = "pgaudit.log"
      value = "write,function,ddl"
    }
  ]
  use_name_prefix = false
}

