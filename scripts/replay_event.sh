#!/usr/bin/env bash
# Deliver the very same message (same message id) again and again.
set -euo pipefail

ROOT="/root/task"
FIXTURE="${1:-$ROOT/fixtures/valid_refund.json}"
COUNT="${2:-2}"

if [[ ! -f "$FIXTURE" ]]; then
  echo "fixture not found: $FIXTURE" >&2
  exit 1
fi

STEM="$(basename "$FIXTURE" .json)"
EVENT=$(mktemp)
python3 "$ROOT/scripts/make_event.py" --message-id "replay-$STEM" "$FIXTURE" > "$EVENT"

for i in $(seq 1 "$COUNT"); do
  bash "$ROOT/scripts/invoke.sh" "$EVENT"
done

rm -f "$EVENT"
