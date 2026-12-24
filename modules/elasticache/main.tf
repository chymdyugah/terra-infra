terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
    }
  }
}

resource "random_string" "sg_suffix" {
  length = 6
  special = false
  upper   = false
}

resource "aws_security_group" "elasticache_service_sg" {
  name = "${var.name}-cache-sg-${random_string.sg_suffix.result}"
  vpc_id = var.vpc_id

  tags = {
    Name = "${var.name}-cache-sg-${random_string.sg_suffix.result}"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_egress_rule" "this" { 
  security_group_id = aws_security_group.elasticache_service_sg.id
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}

resource "aws_vpc_security_group_ingress_rule" "this" {
  for_each = var.sg_ingress_rules

  security_group_id = aws_security_group.elasticache_service_sg.id
  cidr_ipv4   = lookup(each.value, "cidr_ipv4", null)
  from_port   = each.value.from_port
  ip_protocol = each.value.ip_protocol
  to_port     = each.value.to_port
  referenced_security_group_id = lookup(each.value, "referenced_security_group_id", null)
}

resource "aws_elasticache_replication_group" "replication_group" {
  at_rest_encryption_enabled = true
  auto_minor_version_upgrade = true
  automatic_failover_enabled = false
  cluster_mode               = "disabled"
  data_tiering_enabled       = false
  description                = "elasticache replication group"
  engine                     = var.engine
  engine_version             = var.engine_version
  ip_discovery               = "ipv4"
  multi_az_enabled           = false
  network_type               = "ipv4"
  node_type                  = "cache.t3.small"
  num_cache_clusters         = var.num_cache_clusters
  parameter_group_name       = var.parameter_group_name
  port                       = var.port
  replication_group_id       = var.replication_group_id
  security_group_ids         = [aws_security_group.elasticache_service_sg.id]
  subnet_group_name          = var.subnet_group_name
  transit_encryption_enabled = true
  transit_encryption_mode    = "preferred"
  apply_immediately          = true
}

