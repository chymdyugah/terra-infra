terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
    }
  }
}

data "aws_caller_identity" "current" {}

resource "aws_sns_topic" "topic" {
  display_name                             = var.name
  name                                     = var.name
  tracing_config                           = "PassThrough"
}

resource "aws_sns_topic_policy" "this" {
  arn = aws_sns_topic.topic.arn

  policy = data.aws_iam_policy_document.sns_topic_policy.json
}

data "aws_iam_policy_document" "sns_topic_policy" {
  policy_id = "__default_policy_ID"

  statement {
    actions = [
      "SNS:Subscribe",
      "SNS:SetTopicAttributes",
      "SNS:RemovePermission",
      "SNS:Receive",
      "SNS:Publish",
      "SNS:ListSubscriptionsByTopic",
      "SNS:GetTopicAttributes",
      "SNS:DeleteTopic",
      "SNS:AddPermission",
    ]

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceOwner"

      values = [
        "${data.aws_caller_identity.current.account_id}",
      ]
    }

    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    resources = [
      aws_sns_topic.topic.arn,
    ]

    sid = "__default_statement_ID"
  }

  statement {
    actions = [
      "SNS:Subscribe",
      "SNS:Receive",
      "SNS:Publish",
      "SNS:ListSubscriptionsByTopic",
      "SNS:GetTopicAttributes",
    ]

    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::026951010989:root"]
    }

    resources = [
      aws_sns_topic.topic.arn,
    ]

    sid = "HyperrailsAccountAccess"
  }
}

locals {
  sqs_arn_map = { for idx, arn in var.sqs_arn_list : "sqs_${idx}" => arn }
}

resource "aws_sns_topic_subscription" "subscription" {
  for_each = local.sqs_arn_map

  endpoint             = each.value
  protocol             = "sqs"
  raw_message_delivery = true
  topic_arn            = aws_sns_topic.topic.arn
}

locals {
  email_map = { for idx, email in var.email_list : "email_${idx}" => email }
}

resource "aws_sns_topic_subscription" "email_subscription" {
  for_each = local.email_map

  endpoint             = each.value
  protocol             = "email"
  topic_arn            = aws_sns_topic.topic.arn
}

locals {
  https_map = { for idx, https_endpoint in var.https_endpoint_list : "https_${idx}" => https_endpoint }
}

resource "aws_sns_topic_subscription" "https_subscription" {
  for_each = local.https_map

  endpoint             = each.value
  protocol             = "https"
  raw_message_delivery = true
  topic_arn            = aws_sns_topic.topic.arn
}
