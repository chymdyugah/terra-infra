variable "customer_bgn_asn" {
  description = "The BGP ASN for the customer gateway."
  type        = number
}

variable "customer_public_ip" {
  description = "The public IP address of the customer gateway."
  type        = string
}

variable "cgw_name" {
  description = "The name of the customer gateway."
  type        = string
}

variable "vpc_id" {
  description = "The ID of the VPC to which the VPN gateway will be attached."
  type        = string
}

variable "vpn_gw_name" {
  description = "The name of the VPN gateway."
  type        = string
}

variable "tunnel1_bgn_log_group_name" {
  description = "The name of the CloudWatch log group for tunnel 1 BGP logs."
  type        = string
}

variable "tunnel1_log_group_name" {
  description = "The name of the CloudWatch log group for tunnel 1 logs."
  type        = string
}

variable "tunnel2_bgn_log_group_name" {
  description = "The name of the CloudWatch log group for tunnel 2 BGP logs."
  type        = string
}

variable "tunnel2_log_group_name" {
  description = "The name of the CloudWatch log group for tunnel 2 logs."
  type        = string
}

variable "route_table_ids" {
  description = "A list of route table IDs to which the VPN connection will be associated."
  type        = list(string)
}

variable "customer_network_cidr" {
  description = "The CIDR block of the customer network."
  type        = string
}

variable "tunnel1_dpd_timeout_action" {
  description = "The action to take when the DPD timeout occurs for tunnel 1."
  type        = string
  default     = "restart"
}

variable "tunnel2_dpd_timeout_action" {
  description = "The action to take when the DPD timeout occurs for tunnel 2."
  type        = string
  default     = "restart"
}

variable "tunnel1_dpd_timeout_seconds" {
  description = "The number of seconds to wait before timing out the DPD for tunnel 1."
  type        = number
  default     = 45
}

variable "tunnel2_dpd_timeout_seconds" {
  description = "The number of seconds to wait before timing out the DPD for tunnel 2."
  type        = number
  default     = 45
}

variable "tunnel1_ike_versions" {
  description = "The IKE versions to use for tunnel 1."
  type        = list(string)
  default     = ["ikev2"]
}

variable "tunnel2_ike_versions" {
  description = "The IKE versions to use for tunnel 2."
  type        = list(string)
  default     = ["ikev2"]
}

variable "tunnel1_phase1_dh_group_numbers" {
  description = "The Diffie-Hellman group numbers to use for phase 1 of tunnel 1."
  type        = list(number)
  default     = [14]
}

variable "tunnel2_phase1_dh_group_numbers" {
  description = "The Diffie-Hellman group numbers to use for phase 1 of tunnel 2."
  type        = list(number)
  default     = [14]
}

variable "tunnel1_phase2_dh_group_numbers" {
  description = "The Diffie-Hellman group numbers to use for phase 2 of tunnel 1."
  type        = list(number)
  default     = [14]
}

variable "tunnel2_phase2_dh_group_numbers" {
  description = "The Diffie-Hellman group numbers to use for phase 2 of tunnel 2."
  type        = list(number)
  default     = [14]
}

variable "tunnel1_phase2_encryption_algorithms" {
  description = "The encryption algorithms to use for phase 2 of tunnel 1."
  type        = list(string)
  default     = ["AES256"]
}

variable "tunnel2_phase2_encryption_algorithms" {
  description = "The encryption algorithms to use for phase 2 of tunnel 2."
  type        = list(string)
  default     = ["AES256"]
}

variable "tunnel1_phase2_integrity_algorithms" {
  description = "The integrity algorithms to use for phase 2 of tunnel 1."
  type        = list(string)
  default     = ["SHA2-256"]
}

variable "tunnel2_phase2_integrity_algorithms" {
  description = "The integrity algorithms to use for phase 2 of tunnel 2."
  type        = list(string)
  default     = ["SHA2-256"]
}

variable "tunnel1_phase1_lifetime_seconds" {
  description = "The lifetime in seconds for phase 1 of tunnel 1."
  type        = number
  default     = 28800
}

variable "tunnel2_phase1_lifetime_seconds" {
  description = "The lifetime in seconds for phase 1 of tunnel 2."
  type        = number
  default     = 28800
}

variable "tunnel1_phase2_lifetime_seconds" {
  description = "The lifetime in seconds for phase 2 of tunnel 1."
  type        = number
  default     = 3600
}

variable "tunnel2_phase2_lifetime_seconds" {
  description = "The lifetime in seconds for phase 2 of tunnel 2."
  type        = number
  default     = 3600
}

variable "tunnel1_startup_action" {
  description = "The startup action for tunnel 1."
  type        = string
  default     = "add"
}

variable "tunnel2_startup_action" {
  description = "The startup action for tunnel 2."
  type        = string
  default     = "add"
}