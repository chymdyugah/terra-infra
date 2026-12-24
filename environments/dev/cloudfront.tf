module "status-website" {
  source = "terraform-aws-modules/cloudfront/aws"
  version = "5.0.1"

  aliases = ["dev-status.chymdy.one"]

  enabled             = true
  is_ipv6_enabled     = true
  price_class         = "PriceClass_All"
  retain_on_delete    = false
  wait_for_deployment = true

  create_monitoring_subscription = false
  create_origin_access_control = true
  create_origin_access_identity = false

  origin_access_control = {
    "chymdy-status.s3.us-east-1.amazonaws.com" = {
      name             = "chymdy-status.s3.us-east-1.amazonaws.com"
      description      = ""
      origin_type      = "s3"
      signing_behavior = "always"
      signing_protocol = "sigv4"
    }
  }

  origin = {
    "chymdy-status.s3.us-east-1.amazonaws.com" = {
      domain_name = "chymdy-status.s3.us-east-1.amazonaws.com"
      origin_access_control_id = "E23L8RN9T86Q67"
    }
  }

  default_cache_behavior = {
    target_origin_id           = "chymdy-status.s3.us-east-1.amazonaws.com"
    viewer_protocol_policy     = "redirect-to-https"
    cache_policy_id          = "658327ea-f89d-4fab-a63d-7e88639e58f6"
    use_forwarded_values       = false

    allowed_methods = ["GET", "HEAD"]
    cached_methods  = ["GET", "HEAD"]
    compress        = true
    query_string    = true
  }

  custom_error_response = [
    {
      error_caching_min_ttl = "10"
      error_code            = "403"
      response_code         = "200"
      response_page_path    = "/index.html"
    },
    {
      error_caching_min_ttl = "10"
      error_code            = "404"
      response_code         = "200"
      response_page_path    = "/index.html"
    }
  ]

  viewer_certificate = {
    acm_certificate_arn = module.chymdy_one.certificate_arn
    ssl_support_method  = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

}
