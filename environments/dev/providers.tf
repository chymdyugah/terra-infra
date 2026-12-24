terraform {
  backend "s3" {
    bucket       = "chymdy-terraform-state-bucket"
    key          = "global/terraform.tfstate"
    region       = "us-west-1"
    use_lockfile = true
    # dynamodb_table = "terraform-locks"
    encrypt = true

  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.44.0"
    }

    random = {
      source  = "hashicorp/random"
      version = "3.7.2"
    }
  }

  required_version = ">= 1.5.6"
}

provider "aws" {
  # Configuration options
  region = "us-west-1"
  alias  = "usw1"
}

provider "aws" {
  # Configuration options
  region = "us-east-1"
  alias  = "use1"
}

provider "aws" {
  # Configuration options
  region = "us-east-2"
  alias  = "use2"
}


resource "aws_s3_bucket" "terraform_state" {
  bucket = "chymdy-terraform-state-bucket"

  tags = {
    Name        = "Terraform State Bucket"
    Environment = "Dev"
  }

}

resource "aws_s3_bucket_versioning" "terraform_state_versioning" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state_encryption" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# resource "aws_dynamodb_table" "terraform_locks" {
#   name         = "terraform-locks"
#   billing_mode = "PAY_PER_REQUEST"
#   hash_key     = "LockID"

#   attribute {
#     name = "LockID"
#     type = "S"
#   }

#   tags = {
#     Name        = "Terraform Locks Table"
#     Environment = "Dev"
#   }
# }

data "terraform_remote_state" "prod" {
  backend = "s3"
  config = {
    bucket = "chymdy-prod-terraform-state-bucket"
    key    = "global/terraform.tfstate"
    region = "us-east-2"
  }
}

data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}
locals {
  account_id = data.aws_caller_identity.current.account_id
  partition  = data.aws_partition.current.partition
}
