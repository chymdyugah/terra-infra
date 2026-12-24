# This module shares the existing dev Terraform backend and state.
# GitHub App credentials and the webhook secret are supplied through existing
# SSM parameters so their values are not copied into Terraform state.
module "github_runners" {
  source  = "github-aws-runners/github-runner/aws"
  version = "8.0.0"

  providers = {
    aws = aws.use1
  }

  prefix     = "chymdy-dev-runners"
  aws_region = "us-east-1"
  vpc_id     = module.dev-network.vpc_id
  subnet_ids = module.dev-network.private_subnets

  github_app = {
    id_ssm = {
      name = "/github/runner/app_id"
      arn  = "arn:${local.partition}:ssm:us-east-1:${local.account_id}:parameter/github/runner/app_id"
    }
    key_base64_ssm = {
      name = "/github/runner/app_key"
      arn  = "arn:${local.partition}:ssm:us-east-1:${local.account_id}:parameter/github/runner/app_key"
    }
    webhook_secret_ssm = {
      name = "/github/runner/webhook_secret"
      arn  = "arn:${local.partition}:ssm:us-east-1:${local.account_id}:parameter/github/runner/webhook_secret"
    }
  }

  # Upload the Lambda ZIPs from the same release as the module to this bucket.
  lambda_s3_bucket      = module.github-runner-lambda-s3.s3_bucket_id
  webhook_lambda_s3_key = "github-runners/v8.0.0/webhook.zip"
  runners_lambda_s3_key = "github-runners/v8.0.0/runners.zip"
  syncer_lambda_s3_key  = "github-runners/v8.0.0/runner-binaries-syncer.zip"

  enable_organization_runners   = true
  enable_ephemeral_runners      = true
  runner_group_name             = "chymdy-dev"
  runner_extra_labels           = ["dev-general"]
  repository_white_list         = []
  runners_maximum_count         = 2
  instance_types                = ["m6i.large", "m6a.large", "m5.large"]
  instance_target_capacity_type = "spot"

  block_device_mappings = [{
    volume_size           = 60
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }]

  # Until an AMI is supplied, the module installs the runner at boot.
  ami = {
    filter = {
      name  = ["runner-ami"]
      state = ["available"]
    }
    owners = [local.account_id]
  }
  # ami = null

  enable_userdata = true

  tags = {
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}

output "github_runner_webhook_endpoint" {
  description = "Configure the GitHub App workflow_job webhook to send events here."
  value       = module.github_runners.webhook.endpoint
}
