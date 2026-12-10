#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/_lib.sh"

REFUND_ID="rfd-2024-1999"
ACCOUNT="acct-market-4999"
EXPECTED_CENTS="7599"

bash "$ROOT/scripts/reset_state.sh" >/dev/null

WORK=$(mktemp -d)
python3 "$ROOT/scripts/make_event.py" "$ROOT/fixtures/slow_refund.json" > "$WORK/a.json"
python3 "$ROOT/scripts/make_event.py" "$ROOT/fixtures/slow_refund.json" > "$WORK/b.json"

# The slow refund arrives twice at the same moment.
bash "$ROOT/scripts/invoke.sh" "$WORK/a.json" --strict > "$WORK/a.out" 2>&1 &
pid_a=$!
bash "$ROOT/scripts/invoke.sh" "$WORK/b.json" --strict > "$WORK/b.out" 2>&1 &
pid_b=$!

failed=0
wait "$pid_a" || failed=1
wait "$pid_b" || failed=1

if (( failed )); then
  cat "$WORK/a.out" "$WORK/b.out" >&2
  rm -rf "$WORK"
  echo "expected both deliveries of the slow refund to finish without a function error" >&2
  exit 1
fi
rm -rf "$WORK"

ledger_count=$(ledger_count_for "$REFUND_ID")
balance=$(balance_for "$ACCOUNT")

if [[ "$ledger_count" != "1" ]]; then
  echo "expected one ledger settlement for $REFUND_ID, found $ledger_count" >&2
  exit 1
fi

if [[ "$balance" != "$EXPECTED_CENTS" ]]; then
  echo "expected $ACCOUNT to be refunded $EXPECTED_CENTS cents in total, found $balance" >&2
  exit 1
fi

echo "slow refund check passed"
