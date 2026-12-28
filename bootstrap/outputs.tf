output "state_bucket" {
  value = aws_s3_bucket.state.id
}

output "lock_table" {
  value = aws_dynamodb_table.lock.name
}

# Written to infra/backend.hcl by scripts/bootstrap-backend.sh and passed to `terraform init -backend-config`.
output "backend_config" {
  description = "Backend settings for ../infra (partial backend configuration)"
  value       = <<-EOT
    bucket         = "${aws_s3_bucket.state.id}"
    region         = "${var.aws_region}"
    dynamodb_table = "${aws_dynamodb_table.lock.name}"
  EOT
}
