variable "aws_region" {
  type    = string
  default = "ap-south-2"
}

variable "environment" {
  type    = string
  default = "dev"
  validation {
    condition     = contains(["dev", "demo"], var.environment)
    error_message = "Only dev or demo environments are allowed."
  }
}
