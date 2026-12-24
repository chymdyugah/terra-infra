variable "api_gateway_name" {
  description = "Name of the API Gateway"
  type        = string
}

variable "api_gateway_protocol_type" {
  description = "Protocol Type for the API Gateway"
  type        = string
}

variable "routes" {
  description = <<EOT
Map of routes to integration configs.
Example:
{
  "GET /users" = {
    integration_uri    = aws_lambda_function.get_users.arn
  }
  "ANY /orders/{proxy+}" = {
    integration_uri    = module.gateway.url
  }
  "ANY /orders" = {
    integration_uri    = aws_apigatewayv2_vpc_link.this.id
  }
}
EOT
  type = any
}

variable "vpc_link_name" {
  description = "Name of the VPC Link"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where the resources are deployed"
  type        = string
}

variable "private_subnets" {
  description = "A list of private subnet ids for the vpc link"
  type = list(string)
  default = []
}

variable "use_vpc_link" {
  description = "Whether to use VPC Link for the integrations"
  type        = bool
  default     = false
}

variable "create_vpc_link" {
  type = bool
  default = false
}

variable "integrations" {
  description = <<EOT
Map of routes to integration configs.
Example:
{
  "GET /users" = {
    integration_type   = "AWS_PROXY"
    integration_uri    = aws_lambda_function.get_users.arn
    integration_method = "POST"
  }
  "ANY /orders/{proxy+}" = {
    integration_type   = "HTTP_PROXY"
    integration_uri    = module.gateway.url
    integration_method = "POST"
  }
  "ANY /orders" = {
    integration_type   = "HTTP_PROXY"
    integration_uri    = listener_arn
    integration_method = "POST"
    integration_connection_type = "VPC_LINK"
  }
}
EOT
  type = map(object({
    integration_type   = string
    integration_uri    = string
    integration_method = string
    payload_format_version = optional(string)
    integration_connection_type = optional(string)
    use_vpc_link = optional(bool, false)
  }))
}
