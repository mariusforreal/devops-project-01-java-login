# Remote state in S3 with DynamoDB locking (created by ../bootstrap).
#
# This is a partial configuration: the account-specific values (bucket, region, dynamodb_table)
# live in backend.hcl, which scripts/bootstrap-backend.sh generates and git ignores. Initialise with:
#
#   terraform init -backend-config=backend.hcl
terraform {
  backend "s3" {
    key     = "three-tier-java-app/terraform.tfstate"
    encrypt = true
  }
}
