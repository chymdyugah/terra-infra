variable "secret_json" {
  type    = map(any)
  sensitive = true
}

variable "name" {
  type = string
}

variable "tags" {
  type = map(string)
  default = {}
}