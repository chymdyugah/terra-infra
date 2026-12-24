output "acl_association_arns" {
  description = "ARNs of all associated resources"
  value       = [for assoc in aws_wafv2_web_acl_association.acl_association : assoc.resource_arn]
  sensitive   = false
}

output "waf_web_acl_arn" {
  description = "The ARN of the WAF Web ACL"
  value       = aws_wafv2_web_acl.web_acl.arn
  sensitive   = false
}