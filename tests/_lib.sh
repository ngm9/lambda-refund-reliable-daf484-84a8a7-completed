#!/usr/bin/env bash
# Small helpers shared by the check scripts.

ROOT="/root/task"
LEDGER_TABLE="refund-settlement-ledger"
BALANCES_TABLE="refund-customer-balances"

# How many ledger rows exist for a refund id.
ledger_count_for() {
  aws dynamodb scan --table-name "$LEDGER_TABLE" --output json | python3 -c '
import json, sys
refund_id = sys.argv[1]
data = json.load(sys.stdin)
print(sum(1 for item in data.get("Items", []) if item.get("refund_id", {}).get("S") == refund_id))
' "$1"
}

# The refunded total (in cents) recorded for a customer account, 0 when there is none.
balance_for() {
  aws dynamodb get-item --table-name "$BALANCES_TABLE" \
    --key "{\"customer_account_id\":{\"S\":\"$1\"}}" --output json | python3 -c '
import json, sys
text = sys.stdin.read().strip()
data = json.loads(text) if text else {}
print(data.get("Item", {}).get("refunded_cents", {}).get("N", "0"))
'
}

# How many rows in either table mention a piece of text.
rows_mentioning() {
  {
    aws dynamodb scan --table-name "$LEDGER_TABLE" --output json
    aws dynamodb scan --table-name "$BALANCES_TABLE" --output json
  } | grep -c -F -- "$1" || true
}
