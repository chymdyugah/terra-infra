terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
    }
  }
}

resource "aws_elasticache_subnet_group" "public" {
  name        = "public"
  subnet_ids  = var.subnet_ids
}
