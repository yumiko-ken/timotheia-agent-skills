#!/usr/bin/env bash
# TB-N06 replay: HyperEVM settlement is not expressible on Timotheia today.
# Two unsigned builder calls; no transaction is sent and no funds move.
set -u
PAYER=0x7403782C017451a4572B6F2CB9eE62c612Ced568
PAYEE=0xd73C6dc5319F4f650aeE6F15aBDE5Db415AC1182
ARBITER=0x000000000000000000000000000000000000dEaD

echo "== 1. Build an arbiter_escrow Agreement on HyperEVM"
curl -s -w '\nHTTP %{http_code}\n' -X POST https://api.timotheia.com/api/v1/templates \
  -H 'content-type: application/json' \
  -d "{\"template\":\"arbiter_escrow\",\"chain\":\"hyperevm\",\"payer\":\"$PAYER\",\"payee\":\"$PAYEE\",\"arbiter\":\"$ARBITER\",\"amount\":\"20\"}"
# Observed 2026-12-25:
# 503 {"error":{"code":"unavailable","message":"Agreements are not live on HyperEVM yet.",...}}

echo
echo "== 2. List templates for HyperEVM"
curl -s -w '\nHTTP %{http_code}\n' "https://api.timotheia.com/api/v1/templates?chain=hyperevm"
# Observed 2026-12-25:
# 400 {"error":{"code":"bad_request","message":"chain must be robinhood (default), base, arc, elysium or solana.",...}}
