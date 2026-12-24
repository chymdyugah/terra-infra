output "topic_arn" {
  value = aws_sns_topic.topic.arn
}

output "subscription_arns" {
  description = "ARNs of all associated resources"
  value       = [for subscription in aws_sns_topic_subscription.subscription : subscription.endpoint]
}
