variable "name" {}
variable "vpc_id" {}
variable "sg_ingress_rules" {
  type = map(object({
    from_port                    = optional(number)
    to_port                      = optional(number)
    ip_protocol                  = string
    cidr_ipv4                    = optional(string)
    referenced_security_group_id = optional(string)
  }))
  description = "Map of ingress rules for the security group"
  default     = {}
}
variable "description" {
  type        = string
  description = "Description of the security group"
  default     = "Managed by Terraform"
}