variable "name" {
  description = "Name prefix for all resources"
  type        = string
}

variable "vpc_cidr" {
  type = string
}

variable "az_count" {
  type = number
}

variable "single_nat_gateway" {
  description = "One shared NAT gateway (cheaper) vs. one per AZ (highly available)"
  type        = bool
}
