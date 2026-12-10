#!/usr/bin/env bash
# Empty both tables so an experiment starts from a clean slate.
set -euo pipefail

wipe_table() {
  local table="$1" key="$2"
  local scan_file
  scan_file=$(mktemp)
  aws dynamodb scan --table-name "$table" --projection-expression "#k" --expression-attribute-names "{\"#k\":\"$key\"}" --output json > "$scan_file"
  python3 - "$scan_file" "$key" <<'PY' | while read -r value; do
import json
import sys
with open(sys.argv[1], "r", encoding="utf-8") as fh:
    data = json.load(fh)
for item in data.get("Items", []):
    value = item.get(sys.argv[2], {}).get("S")
    if value:
        print(value)
PY
    aws dynamodb delete-item --table-name "$table" --key "{\"$key\":{\"S\":\"$value\"}}" >/dev/null || true
  done
  rm -f "$scan_file"
}

wipe_table refund-settlement-ledger settlement_id
wipe_table refund-customer-balances customer_account_id

echo "state reset"
