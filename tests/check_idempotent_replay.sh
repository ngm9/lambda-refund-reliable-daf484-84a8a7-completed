#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/_lib.sh"

REFUND_ID="rfd-2024-1001"
ACCOUNT="acct-market-4811"
EXPECTED_CENTS="4299"

bash "$ROOT/scripts/reset_state.sh" >/dev/null
# The same message delivered twice, then the same refund arriving again under a new message id.
bash "$ROOT/scripts/replay_event.sh" "$ROOT/fixtures/valid_refund.json" 2 >/dev/null
bash "$ROOT/scripts/send_event.sh" "$ROOT/fixtures/valid_refund.json" >/dev/null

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

echo "idempotent replay check passed"
