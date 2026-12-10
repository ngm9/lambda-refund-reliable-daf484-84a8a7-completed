#!/usr/bin/env bash
set -euo pipefail

echo "--- ledger scan ---"
aws dynamodb scan --table-name refund-settlement-ledger --output json

echo "--- customer balances ---"
aws dynamodb scan --table-name refund-customer-balances --output json
