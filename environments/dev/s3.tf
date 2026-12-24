
module "audiomack-reporting-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  bucket = "audiomack-reporting"

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  versioning = {
    status = "Disabled"
  }
}

module "audiomack-reporting-prod-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  bucket = "audiomack-reporting-prod"

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  versioning = {
    status = "Disabled"
  }
}

module "audiomack-reporting-mirror" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  bucket = "audiomack-reporting-mirror"

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  versioning = {
    status = "Disabled"
  }
}

module "aws-cloudtrail-logs-851725227454-ff863634-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  attach_policy = true
  bucket = "aws-cloudtrail-logs-${local.account_id}-ff863634"
  transition_default_minimum_object_size = "varies_by_storage_class"

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = false
    }
  }

  versioning = {
    status = "Disabled"
  }

  lifecycle_rule = [
    {
      id     = "Delete after one year"
      enabled = true

      expiration = {
        days = 365
      }
    }
  ]

  policy = <<POLICY
  {
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "AWSCloudTrailAclCheck20150319-bd29cc48-e61d-4508-a5da-33a1e2cb836e",
            "Effect": "Allow",
            "Principal": {
                "Service": "cloudtrail.amazonaws.com"
            },
            "Action": "s3:GetBucketAcl",
            "Resource": "arn:aws:s3:::aws-cloudtrail-logs-${local.account_id}-ff863634",
            "Condition": {
                "StringEquals": {
                    "AWS:SourceArn": "arn:aws:cloudtrail:us-east-1:${local.account_id}:trail/management-events"
                }
            }
        },
        {
            "Sid": "AWSCloudTrailWrite20150319-e807f4c0-16c1-4b02-946c-8f63ac52c55f",
            "Effect": "Allow",
            "Principal": {
                "Service": "cloudtrail.amazonaws.com"
            },
            "Action": "s3:PutObject",
            "Resource": "arn:aws:s3:::aws-cloudtrail-logs-${local.account_id}-ff863634/AWSLogs/${local.account_id}/*",
            "Condition": {
                "StringEquals": {
                    "AWS:SourceArn": "arn:aws:cloudtrail:us-east-1:${local.account_id}:trail/management-events",
                    "s3:x-amz-acl": "bucket-owner-full-control"
                }
            }
        }
    ]
  }
  POLICY
}

module "aws-cloudtrail-logs-851725227454-ff863634-s3-notification" {
  source  = "terraform-aws-modules/s3-bucket/aws//modules/notification"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  bucket = module.aws-cloudtrail-logs-851725227454-ff863634-s3.s3_bucket_id
  create_sns_policy = false
  
  sns_notifications = {
    delete-notification = {
      topic_arn     = module.audit_log_delete_notification.topic_arn
      events        = ["s3:LifecycleExpiration:*"]
    }
  }
}

module "checkout-inline-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  attach_policy = true
  bucket = "checkout-inline"
  block_public_policy = false
  block_public_acls = false
  ignore_public_acls = false
  restrict_public_buckets = false

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  versioning = {
    status = "Disabled"
  }

  policy = <<POLICY
  {
    "Version": "2008-10-17",
    "Id": "PolicyForCloudFrontPrivateContent",
    "Statement": [
      {
          "Sid": "AllowCloudFrontServicePrincipal",
          "Effect": "Allow",
          "Principal": {
              "Service": "cloudfront.amazonaws.com"
          },
          "Action": "s3:GetObject",
          "Resource": "arn:aws:s3:::checkout-inline/*",
          "Condition": {
              "StringEquals": {
                  "AWS:SourceArn": "${module.v1-checkout.cloudfront_distribution_arn}"
              }
          }
      }
    ]
  }
  POLICY
}

module "chymdy-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  attach_policy = true
  bucket = "chymdy"
  block_public_policy = false
  block_public_acls = false
  ignore_public_acls = false
  restrict_public_buckets = false

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  versioning = {
    status = "Disabled"
  }

  policy = <<POLICY
  {
    "Version": "2012-10-17",
    "Statement": [
      {
        "Sid": "allow-public-read",
        "Effect": "Allow",
        "Principal": "*",
        "Action": [
            "s3:ListBucket",
            "s3:GetObject"
        ],
        "Resource": [
            "arn:aws:s3:::chymdy/*",
            "arn:aws:s3:::chymdy"
        ]
      },
      {
          "Sid": "deny-public-sensitive-docs",
          "Effect": "Deny",
          "Principal": "*",
          "Action": "s3:GetObject",
          "Resource": "arn:aws:s3:::chymdy/business-documents/*",
          "Condition": {
              "StringNotEquals": {
                  "aws:PrincipalAccount": "${local.account_id}"
              }
          }
      }
    ]
  }
  POLICY

  cors_rule = [
    {
      "allowed_headers": [
          "*"
      ],
      "allowed_methods": [
          "GET"
      ],
      "allowed_origins": [
          "*"
      ],
      "expose_headers": []
    }
  ]
}

module "chymdy-checkout-inline-v2-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  attach_policy = true
  bucket = "chymdy-checkout-inline-v2"
  block_public_policy = false
  block_public_acls = false
  ignore_public_acls = false
  restrict_public_buckets = false

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  versioning = {
    status = "Disabled"
  }

  policy = <<POLICY
  {
    "Version": "2008-10-17",
    "Id": "PolicyForCloudFrontPrivateContent",
    "Statement": [
        {
            "Sid": "AllowCloudFrontServicePrincipal",
            "Effect": "Allow",
            "Principal": {
                "Service": "cloudfront.amazonaws.com"
            },
            "Action": "s3:GetObject",
            "Resource": "arn:aws:s3:::chymdy-checkout-inline-v2/*",
            "Condition": {
                "StringEquals": {
                    "AWS:SourceArn": "${module.v2-checkout.cloudfront_distribution_arn}"
                }
            }
        }
    ]
  }
  POLICY
}


module "chymdy-reconciliation-dev-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  attach_policy = true
  bucket = "chymdy-reconciliation-dev"
  block_public_policy = false
  block_public_acls = false
  ignore_public_acls = false
  restrict_public_buckets = false

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  versioning = {
    status = "Disabled"
  }

  policy = <<POLICY
  {
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "allow-public-read",
            "Effect": "Allow",
            "Principal": "*",
            "Action": [
                "s3:ListBucket",
                "s3:GetObject"
            ],
            "Resource": [
                "arn:aws:s3:::chymdy-reconciliation-dev/*",
                "arn:aws:s3:::chymdy-reconciliation-dev"
            ]
        },
        {
            "Sid": "deny-public-sensitive-docs",
            "Effect": "Deny",
            "Principal": "*",
            "Action": "s3:GetObject",
            "Resource": "arn:aws:s3:::chymdy-reconciliation-dev/business-documents/*",
            "Condition": {
                "StringNotEquals": {
                    "aws:PrincipalAccount": "${local.account_id}"
                }
            }
        }
    ]
  }
  POLICY
}

module "chymdy-reconciliation-prod-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  attach_policy = true
  bucket = "chymdy-reconciliation-prod"
  block_public_policy = false
  block_public_acls = false
  ignore_public_acls = false
  restrict_public_buckets = false

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  versioning = {
    status = "Disabled"
  }

  policy = <<POLICY
  {
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "allow-public-read",
            "Effect": "Allow",
            "Principal": "*",
            "Action": [
                "s3:ListBucket",
                "s3:GetObject"
            ],
            "Resource": [
                "arn:aws:s3:::chymdy-reconciliation-prod/*",
                "arn:aws:s3:::chymdy-reconciliation-prod"
            ]
        }
    ]
  }
  POLICY
}

module "chymdy-web-assets-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  attach_policy = true
  bucket = "chymdy-web-assets"
  block_public_policy = false
  block_public_acls = false
  ignore_public_acls = false
  restrict_public_buckets = false

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  versioning = {
    status = "Disabled"
  }

  policy = <<POLICY
  {
    "Version": "2008-10-17",
    "Statement": [
        {
            "Sid": "AllowPublicRead",
            "Effect": "Allow",
            "Principal": {
                "AWS": "*"
            },
            "Action": "s3:GetObject",
            "Resource": "arn:aws:s3:::chymdy-web-assets/*"
        }
    ]
  }
  POLICY

  cors_rule = [
    {
      "allowed_headers": [
          "*"
      ],
      "allowed_methods": [
          "GET"
      ],
      "allowed_origins": [
          "*"
      ],
      "expose_headers": []
    }
  ]
}

module "chymdybucket-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  attach_policy = true
  bucket = "chymdybucket"
  block_public_policy = false
  block_public_acls = false
  ignore_public_acls = false
  restrict_public_buckets = false
  transition_default_minimum_object_size = "all_storage_classes_128K"

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  versioning = {
    status = "Disabled"
  }

  policy = <<POLICY
  {
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Principal": {
                "Service": "elasticloadbalancing.amazonaws.com"
            },
            "Action": "s3:PutObject",
            "Resource": "arn:aws:s3:::chymdybucket/*",
            "Condition": {
                "StringEqualsIfExists": {
                    "aws:SourceAccount": "${local.account_id}"
                }
            }
        },
        {
            "Sid": "Statement1",
            "Effect": "Allow",
            "Principal": "*",
            "Action": "s3:*",
            "Resource": [
                "arn:aws:s3:::chymdybucket",
                "arn:aws:s3:::chymdybucket/*"
            ]
        }
    ]
  }
  POLICY

  lifecycle_rule = [
    {
      id     = "delete elb logs"
      enabled = true

      expiration = {
        days = 3
      }
    }
  ]
}

module "hyperrail-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  attach_policy = true
  bucket = "hyperrail"
  block_public_policy = false
  block_public_acls = false
  ignore_public_acls = false
  restrict_public_buckets = false

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  versioning = {
    status = "Disabled"
  }

  policy = <<POLICY
  {
    "Version": "2012-10-17",
    "Statement": [
      {
        "Sid": "allow-public-read",
        "Effect": "Allow",
        "Principal": "*",
        "Action": [
            "s3:ListBucket",
            "s3:GetObject"
        ],
        "Resource": [
            "arn:aws:s3:::hyperrail/*",
            "arn:aws:s3:::hyperrail"
        ]
      },
      {
          "Sid": "deny-public-sensitive-docs",
          "Effect": "Deny",
          "Principal": "*",
          "Action": "s3:GetObject",
          "Resource": "arn:aws:s3:::hyperrail/business-documents/*",
          "Condition": {
              "StringNotEquals": {
                  "aws:PrincipalAccount": "${local.account_id}"
              }
          }
      }
    ]
  }
  POLICY

  cors_rule = [
    {
      "allowed_headers": [
          "*"
      ],
      "allowed_methods": [
          "GET"
      ],
      "allowed_origins": [
          "*"
      ],
      "expose_headers": []
    }
  ]
}

module "chymdy-infra-store-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  attach_policy = true
  bucket = "chymdy-infra-store"
  block_public_policy = false
  block_public_acls = false
  ignore_public_acls = false
  restrict_public_buckets = false

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  versioning = {
    status = "Disabled"
  }

  policy = <<POLICY
  {
    "Version": "2012-10-17",
    "Statement": [
      {
        "Sid": "allow-public-read",
        "Effect": "Allow",
        "Principal": "*",
        "Action": [
            "s3:ListBucket",
            "s3:GetObject"
        ],
        "Resource": [
            "arn:aws:s3:::chymdy-infra-store/*",
            "arn:aws:s3:::chymdy-infra-store"
        ]
      }
    ]
  }
  POLICY
}

module "hyperail-io-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  bucket = "hyperail.io"
  block_public_policy = true
  block_public_acls = false
  ignore_public_acls = false
  restrict_public_buckets = false

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  versioning = {
    status = "Disabled"
  }

  website = {
    redirect_all_requests_to = {
      host_name = "hyperrail.io"
      protocol = "https"
    }
  }
}

module "www-hyperail-io-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  bucket = "www.hyperail.io"
  block_public_policy = true
  block_public_acls = false
  ignore_public_acls = false
  restrict_public_buckets = false

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
      # blocked_encryption_types = "NONE"
    }
  }

  versioning = {
    status = "Disabled"
  }

  website = {
    redirect_all_requests_to = {
      host_name = "www.hyperrail.io"
      protocol = "https"
    }
  }
}

module "chymdy-status-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  bucket = "chymdy-status"
  block_public_policy = true
  block_public_acls = false
  ignore_public_acls = false
  restrict_public_buckets = false

  policy = <<POLICY
  {
    "Version": "2008-10-17",
    "Id": "PolicyForCloudFrontPrivateContent",
    "Statement": [
        {
            "Sid": "AllowCloudFrontServicePrincipal",
            "Effect": "Allow",
            "Principal": {
                "Service": "cloudfront.amazonaws.com"
            },
            "Action": "s3:GetObject",
            "Resource": "arn:aws:s3:::chymdy-status/*",
            "Condition": {
                "StringEquals": {
                  "AWS:SourceArn": "${module.status-website.cloudfront_distribution_arn}"
                }
            }
        }
    ]
  }
  POLICY
  

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  versioning = {
    status = "Disabled"
  }
}

module "chymdy-status-prod-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  bucket = "chymdy-status-prod"
  block_public_policy = true
  block_public_acls = false
  ignore_public_acls = false
  restrict_public_buckets = false

  policy = <<POLICY
  {
    "Version": "2008-10-17",
    "Id": "PolicyForCloudFrontPrivateContent",
    "Statement": [
        {
            "Sid": "AllowCloudFrontServicePrincipal",
            "Effect": "Allow",
            "Principal": {
                "Service": "cloudfront.amazonaws.com"
            },
            "Action": "s3:GetObject",
            "Resource": "arn:aws:s3:::chymdy-status-prod/*",
            "Condition": {
                "StringEquals": {
                  "AWS:SourceArn": "${module.status-website-prod.cloudfront_distribution_arn}"
                }
            }
        }
    ]
  }
  POLICY
  

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  versioning = {
    status = "Disabled"
  }
}

module "chymdy-signoz-store-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  bucket = "chymdy-signoz-store"
  block_public_policy = true
  block_public_acls = false
  ignore_public_acls = false
  restrict_public_buckets = true
  

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  versioning = {
    status = "Disabled"
  }
}

module "chymdy-fund-simulator-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  bucket = "chymdy-fund-simulator"
  block_public_policy = true
  block_public_acls = false
  ignore_public_acls = false
  restrict_public_buckets = true
  

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  versioning = {
    status = "Disabled"
  }
}

module "hyperrail-fund-simulator-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  bucket = "hyperrail-fund-simulator"
  block_public_policy = true
  block_public_acls = false
  ignore_public_acls = false
  restrict_public_buckets = true
  

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  versioning = {
    status = "Disabled"
  }
}

module "chymdy-transactions-app-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  bucket = "chymdy-transactions-app"
  block_public_policy = true
  block_public_acls = false
  ignore_public_acls = false
  restrict_public_buckets = true
  

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  versioning = {
    status = "Disabled"
  }
}

module "chymdy-case-mgt-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  bucket = "chymdy-case-mgt"
  block_public_policy = true
  block_public_acls = false
  ignore_public_acls = false
  restrict_public_buckets = true
  

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
      bucket_key_enabled = true
    }
  }

  versioning = {
    status = "Disabled"
  }
}

module "ansible-ssm-transfer-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  bucket        = "chymdy-ansible-ssm-${local.account_id}-dev"
  force_destroy = true

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
    }
  }

  versioning = {
    status = "Disabled"
  }

  lifecycle_rule = [
    {
      id      = "delete-abandoned-ansible-transfers"
      enabled = true

      expiration = {
        days = 1
      }

      abort_incomplete_multipart_upload_days = 1
    }
  ]
}

module "github-runner-lambda-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.17.0"
  providers = {
    aws = aws.use1
  }

  bucket        = "github-runner-lambda-dev"
  force_destroy = false

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
    }
  }

  versioning = {
    status = "Disabled"
  }
}
