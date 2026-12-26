module "delete-lambda" {
  source  = "terraform-aws-modules/lambda/aws"
  version = "8.1.2"
  providers = {
    aws : aws.use1
  }

  create_role = false

  function_name                 = "Delete"
  handler                       = "delete.lambda_handler"
  runtime                       = "python3.12"
  source_path                   = "lambda-functions/delete.py"
  lambda_role                   = module.testLambda-role-tdismxmm.arn
  publish                       = false
  logging_log_format            = "JSON"
  logging_system_log_level      = "DEBUG"
  logging_application_log_level = "TRACE"

  cloudwatch_logs_skip_destroy = true
  trigger_on_package_timestamp = false

  tags = {
    Name = "Delete"
  }
}

module "ec2-volume-lambda" {
  source  = "terraform-aws-modules/lambda/aws"
  version = "8.1.2"
  providers = {
    aws = aws.use1
  }

  create_role = false

  function_name                     = "EC2VolumeExpansion"
  handler                           = "extend-signoz-volume.lambda_handler"
  runtime                           = "python3.12"
  source_path                       = "lambda-functions/extend-signoz-volume.py"
  lambda_role                       = module.testLambda-role-tdismxmm.arn
  publish                           = false
  logging_log_format                = "JSON"
  logging_system_log_level          = "DEBUG"
  logging_application_log_level     = "TRACE"
  cloudwatch_logs_retention_in_days = 365
  cloudwatch_logs_skip_destroy      = true
  timeout                           = 300
  trigger_on_package_timestamp      = false

  environment_variables = {
    AUTOMATION_ROLE_ARN = "${module.signoz-volume-expansion-role.arn}"
  }

  tags = {
    Name = "SignozEC2VolumeExpansion"
  }
}

resource "aws_lambda_permission" "cloudwatch_invoke_volume_expansion" {
  provider       = aws.use1
  statement_id   = "AllowCloudWatchAlarmInvocation"
  action         = "lambda:InvokeFunction"
  function_name  = module.ec2-volume-lambda.lambda_function_name
  principal      = "lambda.alarms.cloudwatch.amazonaws.com"
  source_account = data.aws_caller_identity.current.account_id
  source_arn     = module.cloudwatch_metric-alarm.cloudwatch_metric_alarm_arn
}
