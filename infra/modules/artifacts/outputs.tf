output "bucket_name" {
  value = aws_s3_bucket.artifacts.id
}

output "bucket_arn" {
  value = aws_s3_bucket.artifacts.arn
}

output "war_key" {
  value = aws_s3_object.war.key
}

# Content hash of the WAR. It is embedded in the launch template user data so that a new
# release rolls the instances. It is derived from the file itself rather than from S3's ETag,
# which is a multipart value for large objects and would not be stable.
output "war_hash" {
  value      = filemd5(var.war_path)
  depends_on = [aws_s3_object.war]
}
