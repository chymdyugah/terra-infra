module "chymdy-apigw" {
  source  = "terraform-aws-modules/apigateway-v2/aws"
  version = "5.4.1"
  providers = {
    aws = aws.use1
  }

  name          = "service-gateway"
  protocol_type = "HTTP"
  domain_name = "dev-api.chymdy.co"
  create_domain_name = false

  routes = {
    "ANY /actuator/health" : {
      "integration" : {
        "uri"                    : module.be_alb.arn,
        "type"                   : "HTTP_PROXY",
        "method"                 : "ANY",
        "connection_type"        : "VPC_LINK",
        "vpc_link_key"           : "testVpclink",
        "request_parameters"     : {
          "overwrite:header.sourceIp" : "$context.identity.sourceIp"
        }
      }
    }
  }

  vpc_links = {
    testVpclink = {
      security_group_ids = [module.chymdy-webflow-sg.security_group_id]
      subnet_ids         = concat(module.dev-network.private_subnets, module.dev-network.public_subnets)
    }
  }

  stage_access_log_settings = {
    create_log_group = true
    # destination_arn = "arn:aws:logs:us-east-1:${local.account_id}:log-group:api-gateway"
    log_group_name   = "api-gateway"
    log_group_retention_in_days = 7
    format           = jsonencode({
      httpMethod     = "$context.httpMethod"
      ip             = "$context.identity.sourceIp"
      protocol       = "$context.protocol"
      requestId      = "$context.requestId"
      requestTime    = "$context.requestTime"
      responseLength = "$context.responseLength"
      routeKey       = "$context.routeKey"
      status         = "$context.status"
    })

  }
  stage_default_route_settings = {
    detailed_metrics_enabled = false
    throttling_burst_limit   = null
    throttling_rate_limit    = null
  }
}

