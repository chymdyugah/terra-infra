# ACM
module "api_chymdy_com" {
  source = "../../modules/acm"
  providers = {
    aws = aws.use1
  }

  domain_name = "api.chymdy.com"
}

