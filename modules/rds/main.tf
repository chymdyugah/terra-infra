terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
    }
  }
}

resource "random_id" "sg_prefix" {
  byte_length = 8
}

resource "random_string" "db_suffix" {
  length = 6
  special = false
  upper   = false
}

resource "aws_security_group" "rds_service_sg" {
  name = "${var.name}-db-sg-${random_id.sg_prefix.hex}"
  vpc_id = var.vpc_id

  tags = {
    Name = "${var.name}-db-sg-${random_id.sg_prefix.hex}"
  }

  lifecycle {
    create_before_destroy = true
  }
}


resource "aws_vpc_security_group_egress_rule" "this" { 
  security_group_id = aws_security_group.rds_service_sg.id
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}

resource "aws_vpc_security_group_ingress_rule" "this" {
  for_each = var.sg_ingress_rules

  security_group_id = aws_security_group.rds_service_sg.id
  cidr_ipv4   = lookup(each.value, "cidr_ipv4", null)
  from_port   = each.value.from_port
  ip_protocol = each.value.ip_protocol
  to_port     = each.value.to_port
  referenced_security_group_id = lookup(each.value, "referenced_security_group_id", null)
}

resource "aws_db_instance" "rds_instance" {
  allocated_storage    = 20
  db_name              = "${var.name}_db"
  engine               = var.engine
  engine_version       = var.engine_version
  instance_class       = var.instance_class
  username             = var.username
  password             = var.password
  port                 = var.port
  skip_final_snapshot  = true
  apply_immediately    = var.apply_immediately
  deletion_protection  = var.deletion_protection
  max_allocated_storage = var.max_allocated_storage
  vpc_security_group_ids = [aws_security_group.rds_service_sg.id]
  db_subnet_group_name   = var.db_subnet_group_name
  publicly_accessible    = var.publicly_accessible
  identifier             = "${var.name}-db-id-${random_string.db_suffix.result}"
  storage_encrypted      = true
  performance_insights_enabled = var.performance_insights_enabled
  backup_retention_period = 1
  monitoring_interval     = var.monitoring_interval
  monitoring_role_arn     = var.monitoring_role_arn
  option_group_name       = var.option_group_name
  enabled_cloudwatch_logs_exports = var.enabled_cloudwatch_logs_exports
  iam_database_authentication_enabled = var.iam_database_authentication_enabled
}

resource "aws_db_instance" "replica_instance" {
  count = var.has_replica ? 1 : 0
  replicate_source_db  = aws_db_instance.rds_instance.identifier
  engine               = var.engine
  engine_version       = var.engine_version
  instance_class       = var.instance_class
  password             = var.password
  port                 = var.port
  skip_final_snapshot  = true
  apply_immediately    = var.apply_immediately
  deletion_protection  = var.deletion_protection
  max_allocated_storage = var.max_allocated_storage
  vpc_security_group_ids = [aws_security_group.rds_service_sg.id]
  publicly_accessible    = var.publicly_accessible
  identifier             = "${var.name}-db-replica-id-${random_string.db_suffix.result}"
  storage_encrypted      = true
  performance_insights_enabled = var.performance_insights_enabled
}
