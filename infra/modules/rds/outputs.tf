output "endpoint" {
  value = aws_db_instance.this.endpoint
}

output "instance_id" {
  value = aws_db_instance.this.identifier
}

# Depends on the secret version so consumers never start before the credentials exist.
output "secret_arn" {
  value      = aws_secretsmanager_secret.db.arn
  depends_on = [aws_secretsmanager_secret_version.db]
}
