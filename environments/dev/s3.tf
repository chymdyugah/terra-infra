module "aws-cloudtrail-logs-851725227454-ff863634-s3" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.8.2"
  providers = {
    aws = aws.use1
  }

  attach_policy                          = true
  bucket                                 = "aws-cloudtrail-logs-${local.account_id}-ff863634"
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
      id      = "Delete after one year"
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
