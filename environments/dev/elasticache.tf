# Elasticache Infra

resource "aws_elasticache_subnet_group" "private" {
  name       = "private"
  subnet_ids = module.dev-network.private_subnets
  provider   = aws.use1
}

module "valkey" {
  source  = "terraform-aws-modules/elasticache/aws"
  version = "1.10.3"
  providers = {
    aws = aws.use1
  }

  replication_group_id       = "valkey-1"
  create_cluster             = false
  vpc_id                     = module.dev-network.vpc_id
  subnet_group_name          = aws_elasticache_subnet_group.private.name
  node_type                  = "cache.t3.small"
  engine                     = "valkey"
  engine_version             = "8.0"
  port                       = 6379
  num_cache_clusters         = 1
  parameter_group_name       = "default.valkey8"
  auto_minor_version_upgrade = true
  create_subnet_group        = false
  transit_encryption_mode    = "preferred"
  security_group_ids         = [module.chymdy-webflow-sg.security_group_id]
  log_delivery_configuration = {}
  create_security_group      = false
  create_replication_group   = true
}

