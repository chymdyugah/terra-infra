variable "name" {}
variable "engine" {}
variable "engine_version" { nullable = true}
variable "instance_class" {}
variable "deletion_protection" { default = false }
variable "max_allocated_storage" { default = 1000 }
variable "port" {}
variable "apply_immediately" { default = false }
variable "db_subnet_group_name" {}
variable "publicly_accessible" { default = false }
variable "vpc_id" {}
variable "password" { sensitive = true }
variable "username" { sensitive = true}
variable "has_replica" { default = false }
variable "performance_insights_enabled" { default = false }
variable "sg_ingress_rules" {
  type = map(object({
    from_port                    = number
    to_port                      = number
    ip_protocol                  = string
    cidr_ipv4                    = optional(string)
    referenced_security_group_id = optional(string)
  }))
  description = "Map of ingress rules for the security group"
  default     = {}
}
variable "monitoring_interval" {
  type = number
  default = 0
}

variable "monitoring_role_arn" {
  type = string
  default = null
}

variable "option_group_name" {
  type = string
  default = null
}

variable "enabled_cloudwatch_logs_exports" {
  type = list(string)
  default = []
}

variable "iam_database_authentication_enabled" {
  type = bool
  default = false
}
