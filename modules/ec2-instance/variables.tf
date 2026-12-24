variable "instance_name" {
  type        = string
  description = "Name tag for the EC2 instance"
  default     = "ec2-instance"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type"
  default     = "t3.micro"
}

variable "key_name" {
  type        = string
  description = "SSH key pair name"
  default     = ""
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID to launch the instance in"
}

variable "vpc_security_group_ids" {
  type        = list(string)
  description = "List of security group IDs to assign"
  default     = []
}

variable "user_data" {
  type        = string
  description = "User data script for the instance"
  default     = null
}

variable "iam_instance_profile" {
  type        = string
  description = "IAM instance profile name to attach"
  default     = ""
}

variable "root_volume_size" {
  type        = number
  description = "Root EBS volume size (GB)"
}

variable "root_volume_type" {
  type        = string
  description = "Root EBS volume type"
  default     = "gp3"
}

variable "create_eip" {
  type        = bool
  description = "Whether to create and associate an Elastic IP"
  default     = false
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

variable "vpc_id" {
  type        = string
  description = "VPC ID where the instance will be launched"
}

variable "ami_id" {
  type        = string
  description = "AMI ID for the EC2 instance"
}

variable "associate_public_ip_address" {
  type        = bool
  description = "Whether to associate a public IP address"
  default     = true
}
