variable "name" {
  type = string
}

variable "log_group_name" {
  type = string
}

variable "asg_name" {
  type = string
}

variable "rds_instance_id" {
  type = string
}

variable "alb_arn_suffix" {
  type = string
}

variable "target_group_arn_suffix" {
  type = string
}

variable "alert_email" {
  type    = string
  default = ""
}
