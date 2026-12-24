terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
    }
  }
}

resource "random_string" "sg_suffix" {
  length    = 8
  special   = false
}

resource "aws_security_group" "vpc_link_sg" {
  count = var.create_vpc_link ? 1:0

  name = "${var.vpc_link_name}-sg-${random_string.sg_suffix.result}"
  vpc_id = var.vpc_id

  tags = {
    Name = "${var.vpc_link_name}-sg-${random_string.sg_suffix.result}"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "ingress" {
  count = var.create_vpc_link ? 1:0

  security_group_id = aws_security_group.vpc_link_sg[0].id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 80
  ip_protocol = "tcp"
  to_port     = 80
}

resource "aws_vpc_security_group_egress_rule" "egress" {
  count = var.create_vpc_link ? 1:0

  security_group_id = aws_security_group.vpc_link_sg[0].id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}


resource "aws_apigatewayv2_vpc_link" "apigw_vpc_link" {
  count = var.create_vpc_link ? 1:0

  name               = var.vpc_link_name
  security_group_ids = [aws_security_group.vpc_link_sg[0].id]
  subnet_ids         = var.private_subnets

}

resource "aws_apigatewayv2_api" "apigw" {
  name          = var.api_gateway_name
  protocol_type = var.api_gateway_protocol_type
}

resource "aws_apigatewayv2_stage" "apigw_stage" {
  api_id      = aws_apigatewayv2_api.apigw.id
  name        = "$default"
  auto_deploy = true
}

# Each route maps to an integration (Lambda, HTTP backend, etc.)
resource "aws_apigatewayv2_integration" "integrations" {
  for_each = var.integrations

  api_id             = aws_apigatewayv2_api.apigw.id
  integration_type   = each.value.integration_type
  integration_uri    = each.value.integration_uri
  integration_method = each.value.integration_method
  payload_format_version = lookup(each.value, "payload_format_version", "2.0")
  connection_type    = each.value.use_vpc_link ? "VPC_LINK" : lookup(each.value, "integration_connection_type", "INTERNET")
  connection_id      = each.value.use_vpc_link ? aws_apigatewayv2_vpc_link.apigw_vpc_link[0].id : null

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_apigatewayv2_route" "routes" {
  for_each = var.routes

  api_id    = aws_apigatewayv2_api.apigw.id
  route_key = each.key
  target    = "integrations/${aws_apigatewayv2_integration.integrations[each.value.integration_uri].id}"
}
