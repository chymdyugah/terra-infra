terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
    }
  }
}

resource "aws_acm_certificate" "cert" {
  domain_name       = var.domain_name
  subject_alternative_names = var.subject_alternative_names
  validation_method = var.validation_method
  key_algorithm = "RSA_2048"
  certificate_authority_arn = var.certificate_authority_arn

  options {
    certificate_transparency_logging_preference = "ENABLED"
  }

  lifecycle {
    create_before_destroy = true
  }
}
