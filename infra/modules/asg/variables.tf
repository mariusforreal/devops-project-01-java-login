variable "name" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "security_group_id" {
  type = string
}

variable "target_group_arn" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "min_size" {
  type = number
}

variable "max_size" {
  type = number
}

variable "desired_capacity" {
  type = number
}

variable "tomcat_version" {
  type = string
}

variable "artifact_bucket" {
  type = string
}

variable "artifact_bucket_arn" {
  type = string
}

variable "artifact_key" {
  type = string
}

variable "war_hash" {
  description = "WAR content hash; embedded in user data so a new release replaces the instances"
  type        = string
}

variable "db_secret_arn" {
  type = string
}

variable "log_group_name" {
  type = string
}

variable "metrics_namespace" {
  type = string
}
