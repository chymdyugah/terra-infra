# WAFv2

resource "aws_wafv2_web_acl" "test_acl" {
  name        = "test-acl"
  description = "Test WAFv2 ACL"
  scope       = "REGIONAL"

  default_action {
    allow {}
  }

  rule {
    action {
        block {}
    }
    name     = "rate-limit"
    priority = 2
    statement {
        rate_based_statement {
            limit              = 100
            aggregate_key_type = "FORWARDED_IP"
            evaluation_window_sec = 60
            forwarded_ip_config {
              fallback_behavior = "MATCH"
              header_name = "sourceIp"
            }
        }
    }
    visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "rate-limit"
        sampled_requests_enabled   = true
    }
  }


  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "test-acl"
    sampled_requests_enabled   = true
  }
}

resource "aws_wafv2_web_acl_association" "be-alb" {
  provider     = aws.use1
  resource_arn = module.be_alb.arn
  web_acl_arn  = aws_wafv2_web_acl.test_acl.arn
}

resource "aws_wafv2_web_acl_logging_configuration" "test_acl_logging" {
  log_destination_configs = [aws_cloudwatch_log_group.test_acl_logs.arn]
  resource_arn           = aws_wafv2_web_acl.test_acl.arn
}

