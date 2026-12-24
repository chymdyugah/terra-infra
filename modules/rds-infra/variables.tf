variable "public_subnets" {
  description = "List of public subnets"
  type        = list(string)
}

variable "subnet_group_name" {
  description = "The name of the DB subnet group"
  type        = string
  
}