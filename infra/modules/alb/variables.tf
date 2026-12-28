variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "security_group_id" {
  type = string
}

variable "app_port" {
  type    = number
  default = 8080
}

variable "certificate_arn" {
  description = "ACM certificate ARN. Empty means HTTP only"
  type        = string
  default     = ""
}
