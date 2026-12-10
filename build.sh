#!/usr/bin/env bash
set -euo pipefail

ROOT="/root/task"

log() { echo "[build] $*"; }

log "packaging Lambda function"
bash "$ROOT/scripts/package_functions.sh"

log "applying Terraform against AWS"
cd "$ROOT/infra"
terraform init -input=false
terraform apply -auto-approve -input=false

log "running smoke checks"
aws lambda get-function --function-name refund-settlement-worker >/dev/null
aws dynamodb describe-table --table-name refund-settlement-ledger >/dev/null
aws dynamodb describe-table --table-name refund-customer-balances >/dev/null

log "ready"
