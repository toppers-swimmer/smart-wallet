#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   ./scripts/check-deployment.sh <rpc_url> <address1> [address2] ...
#
# Example:
#   ./scripts/check-deployment.sh http://127.0.0.1:8545 0x... 0x...

RPC_URL="${1:-}"
shift || true

if [ -z "$RPC_URL" ] || [ "$#" -lt 1 ]; then
  echo "Usage: ./scripts/check-deployment.sh <rpc_url> <address1> [address2]..." >&2
  exit 1
fi

if ! command -v cast >/dev/null 2>&1; then
  echo "Error: 'cast' not found. Install Foundry (https://book.getfoundry.sh/)." >&2
  exit 1
fi

echo "🔎 Checking contract bytecode via RPC: $RPC_URL"
echo

for addr in "$@"; do
  echo "Address: $addr"
  code="$(cast rpc eth_getCode "$addr" latest --rpc-url "$RPC_URL")"

  if [ "$code" = "0x" ]; then
    echo "❌ No bytecode found (not deployed / wrong network / wrong address)"
  else
    echo "✅ Bytecode found"
  fi

  echo
done
