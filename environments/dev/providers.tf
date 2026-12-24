terraform {
  backend "local" {
    path          = "terraform.tfstate"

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
  region = "us-east-1"
  alias  = "use1"
}



data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}
locals {
  account_id = data.aws_caller_identity.current.account_id
  partition  = data.aws_partition.current.partition
}
