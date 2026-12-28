output "bucket_name" {
  value = aws_s3_bucket.artifacts.id
}

output "bucket_arn" {
  value = aws_s3_bucket.artifacts.arn
}

output "war_key" {
  value = aws_s3_object.war.key
}

# Changes whenever a new WAR is uploaded; used to roll the instances.
output "war_etag" {
  value = aws_s3_object.war.etag
}
