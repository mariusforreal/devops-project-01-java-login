#!/usr/bin/env bash
# Build the WAR and apply the infrastructure. Terraform uploads the WAR to S3 and the
# Auto Scaling group performs a rolling instance refresh when the WAR changes.
#
# Usage: scripts/deploy.sh [plan|apply]    (default: plan)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ACTION="${1:-plan}"

echo "==> Building application"
(cd "$ROOT/app" && mvn -B -ntp clean package)

echo "==> Terraform init"
cd "$ROOT/infra"
if [ ! -f backend.hcl ]; then
  echo "infra/backend.hcl not found. Run scripts/bootstrap-backend.sh first to create the remote state backend." >&2
  exit 1
fi
terraform init -input=false -backend-config=backend.hcl

case "$ACTION" in
  plan)
    terraform plan -input=false
    ;;
  apply)
    terraform apply -input=false
    echo
    terraform output app_url
    ;;
  *)
    echo "Unknown action: $ACTION (use plan or apply)" >&2
    exit 1
    ;;
esac
