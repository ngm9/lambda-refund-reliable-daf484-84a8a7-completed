#!/usr/bin/env bash
# Invoke the deployed function once with a batch event file and show what came back.
# Usage: invoke.sh <event.json> [--strict]   (--strict exits non-zero on a function error)
set -euo pipefail

EVENT="${1:?usage: invoke.sh <event.json> [--strict]}"
STRICT="${2:-}"

OUT=$(mktemp)
META=$(aws lambda invoke --function-name refund-settlement-worker --payload "fileb://$EVENT" "$OUT" --output json)
ERR=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1]).get("FunctionError", ""))' "$META")

if [[ -n "$ERR" ]]; then
  echo "function error: $ERR"
fi
echo "response:"
cat "$OUT"
echo
rm -f "$OUT"

if [[ -n "$ERR" && "$STRICT" == "--strict" ]]; then
  exit 1
fi
