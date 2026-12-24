# variable "github_runner_app_id_ssm_name" {
#   description = "Name of an existing SSM parameter holding the GitHub App ID, including its leading slash."
#   type        = string
# }

# variable "github_runner_app_key_ssm_name" {
#   description = "Name of an existing SecureString SSM parameter holding the base64-encoded GitHub App private key, including its leading slash."
#   type        = string
# }

# variable "github_runner_webhook_secret_ssm_name" {
#   description = "Name of an existing SecureString SSM parameter holding the GitHub webhook secret, including its leading slash."
#   type        = string
# }

# variable "github_runner_lambda_bucket" {
#   description = "Existing S3 bucket in us-east-1 containing the v8.0.0 runner Lambda ZIPs."
#   type        = string
# }

# variable "github_runner_repositories" {
#   description = "Full owner/repository names allowed to use the dev runner."
#   type        = list(string)
#   default     = []
#   # validation {
#   #   condition     = length(var.github_runner_repositories) > 0
#   #   error_message = "Allow at least one specific repository for the dev runner."
#   # }
# }

# variable "github_runner_group_name" {
#   description = "Existing GitHub organization runner group assigned to the dev runners."
#   type        = string
#   default     = "chymdy-dev"
# }

# variable "github_runner_ami_name" {
#   description = "Exact name of a tested runner AMI in this AWS account. Null uses the module's boot-time installation."
#   type        = string
#   default     = null
# }
