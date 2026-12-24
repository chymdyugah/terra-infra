variable "name" {
  type    = string
}

variable "vpc_id" {
  type    = string  
}

variable "port" {
  type    = number
  default = 6379
}

variable "engine" {
  type    = string
  default = "valkey"
}

variable "engine_version" {
  type    = string
  default = "8.0"
}

variable "num_cache_clusters" {
  type    = number
  default = 1
}

variable "parameter_group_name" {
  type    = string
  default = "default.valkey8.0"
}

variable "replication_group_id" {
  type    = string
}

variable "subnet_group_name" {
  type    = string
}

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
