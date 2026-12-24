variable "sqs_arn_list" {
  type = list(string)
  default = []
}

variable "name" {
  type = string
}

variable "email_list" {
  type = list(string)
  default = []
}

variable "https_endpoint_list" {
  type = list(string)
  default = []
}
