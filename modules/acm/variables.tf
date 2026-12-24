variable "domain_name" {
  type = string
}

variable "subject_alternative_names" {
  type = list(string)
  default = []
}

variable "validation_method" {
  type = string
  default = "DNS"
  nullable = true
}

variable "certificate_authority_arn" {
  type = string
  default = null
  nullable = true
}
