#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/_lib.sh"

bash "$ROOT/scripts/reset_state.sh" >/dev/null

EVENT=$(mktemp)
python3 "$ROOT/scripts/make_event.py" \
  "$ROOT/fixtures/valid_refund.json" \
  "$ROOT/fixtures/malformed_refund.json" \
  "$ROOT/fixtures/valid_refund_second.json" > "$EVENT"

if ! bash "$ROOT/scripts/invoke.sh" "$EVENT" --strict; then
  rm -f "$EVENT"
  echo "expected the batch call to finish without a function error even though one record is bad" >&2
  exit 1
fi
rm -f "$EVENT"

first_count=$(ledger_count_for "rfd-2024-1001")
second_count=$(ledger_count_for "rfd-2024-1002")
first_balance=$(balance_for "acct-market-4811")
second_balance=$(balance_for "acct-market-4822")
bad_visible=$(rows_mentioning "corr-rfd-malformed")

if [[ "$first_count" != "1" ]]; then
  echo "expected healthy refund rfd-2024-1001 to settle once, found $first_count" >&2
  exit 1
fi

if [[ "$second_count" != "1" ]]; then
  echo "expected healthy refund rfd-2024-1002 to settle once, found $second_count" >&2
  exit 1
fi

if [[ "$first_balance" != "4299" || "$second_balance" != "1899" ]]; then
  echo "expected balances 4299 and 1899 for the healthy refunds, found $first_balance and $second_balance" >&2
  exit 1
fi

if (( bad_visible < 1 )); then
  echo "expected the bad request to be findable in the tables, but nothing mentions it" >&2
  exit 1
fi

echo "mixed batch isolation check passed"
