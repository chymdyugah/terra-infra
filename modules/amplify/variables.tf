variable "app_name" {
  type = string 
}

variable "repository" {
  type = string 
}

variable "access_token" {
  type      = string
  sensitive = true
}

variable "branches" {
  type = map(object({
    env_vars = map(string)
  }))
}

variable "build_spec" {
  type = string
}
