module "delete-events-event-bridge" {
  source  = "terraform-aws-modules/eventbridge/aws"
  version = "4.2.2"
  providers = {
    aws = aws.use1
  }

  create_bus          = false
  create_log_delivery = false
  create_role         = false
  append_rule_postfix = false
  lambda_target_arns  = [module.delete-lambda.lambda_function_arn]
  targets = {
    DELETE = [
      {
        name            = "delete-lambda"
        arn             = module.delete-lambda.lambda_function_arn
        attach_role_arn = module.testLambda-role-tdismxmm.arn
      },
      {
        name = "delete_event_logs"
        arn  = aws_cloudwatch_log_group.delete_event_logs.arn
      }
    ]
  }
  rules = {
    "DELETE" : {
      event_pattern = jsonencode(
        {
          "detail" : {
            "userIdentity" : {
              "type" : ["IAMUser"]
            },
            "eventName" : [{
              "prefix" : "Delete"
              }, {
              "prefix" : "Terminate"
              }, {
              "prefix" : "Remove"
            }]
          }
        }
      )
      enabled = true
    }
  }
}

