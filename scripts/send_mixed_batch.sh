#!/usr/bin/env bash
# One batch holding a good refund, a bad one and another good one.
set -euo pipefail

ROOT="/root/task"

EVENT=$(mktemp)
python3 "$ROOT/scripts/make_event.py" \
  "$ROOT/fixtures/valid_refund.json" \
  "$ROOT/fixtures/malformed_refund.json" \
  "$ROOT/fixtures/valid_refund_second.json" > "$EVENT"

bash "$ROOT/scripts/invoke.sh" "$EVENT"
rm -f "$EVENT"
echo "sent mixed refund batch"
