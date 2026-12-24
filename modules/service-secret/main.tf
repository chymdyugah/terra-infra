terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
    }
  }
}

resource "aws_secretsmanager_secret" "ecs_secret" {
  name        = var.name
  description = "Secrets for the ECS service"
  tags        = var.tags
}

resource "aws_secretsmanager_secret_version" "ecs_secret_version" {
  secret_id     = aws_secretsmanager_secret.ecs_secret.id
  secret_string = jsonencode(var.secret_json)
}