terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
    }
  }
}

resource "aws_db_subnet_group" "public" {
  name       = var.subnet_group_name
  subnet_ids = var.public_subnets

  lifecycle {
    create_before_destroy = true
  }
}

