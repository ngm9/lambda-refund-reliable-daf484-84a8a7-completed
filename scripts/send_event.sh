#!/usr/bin/env bash
set -euo pipefail

ROOT="/root/task"
FIXTURE="${1:-$ROOT/fixtures/valid_refund.json}"

if [[ ! -f "$FIXTURE" ]]; then
  echo "fixture not found: $FIXTURE" >&2
  exit 1
fi

EVENT=$(mktemp)
python3 "$ROOT/scripts/make_event.py" "$FIXTURE" > "$EVENT"
bash "$ROOT/scripts/invoke.sh" "$EVENT"
rm -f "$EVENT"
echo "sent $(basename "$FIXTURE")"
