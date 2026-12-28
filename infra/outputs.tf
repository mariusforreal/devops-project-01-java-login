output "app_url" {
  description = "URL of the application"
  value       = "${module.alb.https_enabled ? "https" : "http"}://${module.alb.dns_name}"
}

output "alb_dns_name" {
  value = module.alb.dns_name
}

output "artifact_bucket" {
  value = module.artifacts.bucket_name
}

output "asg_name" {
  value = module.asg.asg_name
}

output "rds_endpoint" {
  value = module.rds.endpoint
}

output "db_secret_arn" {
  value = module.rds.secret_arn
}

output "alerts_topic_arn" {
  value = module.monitoring.sns_topic_arn
}
