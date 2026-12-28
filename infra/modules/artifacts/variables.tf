variable "name" {
  type = string
}

variable "war_path" {
  description = "Path to the built WAR file (run `mvn package` in app/ first)"
  type        = string
}
