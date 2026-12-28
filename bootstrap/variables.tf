variable "aws_region" {
  description = "Region for the state bucket and lock table (must match the region in the backend configuration)"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefix for the state bucket and lock table names"
  type        = string
  default     = "javaapp"
}

variable "state_key" {
  description = "Object key of the main configuration's state file inside the bucket"
  type        = string
  default     = "three-tier-java-app/terraform.tfstate"
}
