variable "name" {
  type = string
}

variable "subnet_ids" {
  description = "Database subnet IDs (at least two AZs)"
  type        = list(string)
}

variable "security_group_id" {
  type = string
}

variable "instance_class" {
  type = string
}

variable "multi_az" {
  type = bool
}

variable "db_name" {
  type = string
}

variable "db_username" {
  type = string
}
