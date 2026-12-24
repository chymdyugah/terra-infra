variable "name" {}
variable "vpc_id" {}
variable "private_subnets" { type = list(string) }
variable "public_subnets" { type = list(string) }
variable "cluster_id" {}
variable "execution_role_arn" {}
variable "task_role_arn" {}
variable "desired_count" { default = 1 }
variable "listener_ports" {
  type = map(object({
    protocol = string
    needs_ssl = bool
    domain_name = optional(string)
    certificate_arn = optional(string)
  }))
 }
variable "cpu" { default = 512 }
variable "memory" { default = 1024 }
variable "container_definitions" {
  type = any
}
variable "alb_container_name" {}
variable "alb_container_port" { default = 8080}
variable "task_sg_ingress_rules" {
  type = map(object({
    from_port                    = number
    to_port                      = number
    ip_protocol                  = string
    cidr_ipv4                    = optional(string)
    referenced_security_group_id = optional(string)
    use_alb_sg                   = optional(bool)
  }))
  description = "Map of ingress rules for the task security group"
  default     = {}
}

variable "alb_sg_ingress_rules" {
  type = map(object({
    from_port                    = number
    to_port                      = number
    ip_protocol                  = string
    cidr_ipv4                    = optional(string)
    referenced_security_group_id = optional(string)
  }))
  description = "Map of ingress rules for the ALB security group"
  default     = {}
}

variable "internal" {
  type = bool
  default = false
}

variable "task_sg_name" {
  type = string
  default = null
  nullable = true
}

variable "alb_sg_name" {
  type = string
  default = null
  nullable = true
}

variable "alb_name" {
  type = string
  default = null
  nullable = true
}

variable "target_group_name" {
  type = string
  default = null
  nullable = true
}

variable "health_check_path" {
  type = string
  default = "/actuator/health"
}

variable "client_keep_alive" {
  type = number
  default = 3600
}

variable "idle_timeout" {
  type = number
  default = 60
}

variable "service_name" {
  type = string
  default = null
  nullable = true
}

variable "health_check_grace_period_seconds" {
  type = number
  default = 300
}

variable "task_sg_id" {
  type = string
  default = null
  nullable = true
}

variable "alb_sg_id" {
  type = string
  default = null
  nullable = true
}
