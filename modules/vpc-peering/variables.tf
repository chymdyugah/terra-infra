variable "acceptor_owner_id" {
  description = "The AWS account ID of the owner of the accepter VPC."
  type        = string
  default     = null
}

variable "acceptor_vpc_id" {
  description = "The ID of the accepter VPC."
  type        = string
  default     = null
}

variable "acceptor_cidr_block" {
  description = "The CIDR block of the accepter VPC."
  type        = string
  default     = null
}

variable "requester_vpc_id" {
  description = "The ID of the requester VPC."
  type        = string
  default     = null
}

variable "requester_route_table_ids" {
  description = "A list of route table IDs on the requester VPC to which the peering connection routes will be added."
  type        = list(string)
  default     = []
}

variable "acceptor_route_table_ids" {
  description = "A list of route table IDs on the accepter VPC to which the peering connection routes will be added."
  type        = list(string)
  default     = []
}

variable "peering_name" {
  description = "The name tag for the VPC peering connection."
  type        = string
  default     = null
}

variable "create_connection" {
  description = "Whether to create the VPC peering connection."
  type        = bool
  default     = true
}

variable "requester_cidr_block" {
  description = "The CIDR block of the requester VPC"
  type        = string
  default     = null
}

variable "peering_id" {
  description = "VPC Peering ID"
  type        = string
  default     = null
}

variable "accept_connection" {
  description = "Accept VPC Peering connection request"
  type = bool
  default = false
}
