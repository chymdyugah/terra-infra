
# SNS
module "ec2-status-check-topic" {
  source = "../../modules/sns"
  providers = {
    aws = aws.use1
  }

  name                = "ec2-status-check-topic"
  https_endpoint_list = ["https://n8n.chymdy.co/webhook/ec2-status-checks"]
}
