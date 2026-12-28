variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name, used as a prefix for resource names"
  type        = string
  default     = "javaapp"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "192.168.0.0/16"
}

variable "az_count" {
  description = "Number of availability zones to span"
  type        = number
  default     = 2
}

variable "single_nat_gateway" {
  description = "Use one NAT gateway for all private subnets (cheaper) instead of one per AZ (highly available)"
  type        = bool
  default     = true
}

variable "instance_type" {
  description = "EC2 instance type for the Tomcat servers"
  type        = string
  default     = "t3.small"
}

variable "asg_min_size" {
  type    = number
  default = 2
}

variable "asg_max_size" {
  type    = number
  default = 4
}

variable "asg_desired_capacity" {
  type    = number
  default = 2
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "db_multi_az" {
  description = "Enable Multi-AZ for RDS (the original project used Multi-AZ; costs roughly double)"
  type        = bool
  default     = false
}

variable "db_name" {
  description = "Application database name"
  type        = string
  default     = "UserDB"
}

variable "db_username" {
  description = "RDS master username"
  type        = string
  default     = "admin"
}

variable "tomcat_version" {
  description = "Apache Tomcat 9 version installed on the instances"
  type        = string
  default     = "9.0.125"
}

variable "alert_email" {
  description = "Optional email address subscribed to CloudWatch alarm notifications (empty to skip)"
  type        = string
  default     = ""
}

variable "acm_certificate_arn" {
  description = "Optional ACM certificate ARN. When set, the ALB serves HTTPS on 443 and redirects HTTP to HTTPS"
  type        = string
  default     = ""
}
