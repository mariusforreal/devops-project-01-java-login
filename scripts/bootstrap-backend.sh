#!/usr/bin/env bash
# One-time setup of the Terraform remote-state backend:
#   1. creates the S3 state bucket and DynamoDB lock table (bootstrap/)
#   2. writes infra/backend.hcl with their names
#   3. initialises infra/ against the S3 backend, migrating any existing local state
#
# Usage: scripts/bootstrap-backend.sh [extra terraform apply flags, e.g. -auto-approve]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "==> Creating state bucket and lock table"
cd "$ROOT/bootstrap"
terraform init -input=false
terraform apply "$@"

echo "==> Writing infra/backend.hcl"
terraform output -raw backend_config > "$ROOT/infra/backend.hcl"

cd "$ROOT/infra"

# Keep a copy of any existing local state before it is migrated.
if [ -s terraform.tfstate ]; then
  BACKUP="terraform.tfstate.pre-migration.bak"
  cp terraform.tfstate "$BACKUP"
  echo "==> Backed up local state to infra/$BACKUP"
fi

echo "==> Initialising infra/ with the S3 backend (migrating existing state if present)"
terraform init -input=false -migrate-state -force-copy -backend-config=backend.hcl

echo
echo "Done. State now lives in s3://$(terraform -chdir="$ROOT/bootstrap" output -raw state_bucket)/ with DynamoDB locking."
