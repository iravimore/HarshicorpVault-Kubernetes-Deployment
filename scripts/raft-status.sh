#!/usr/bin/env bash
set -euo pipefail

: "${VAULT_ADDR:?Set VAULT_ADDR to your Vault API endpoint}"
: "${VAULT_CACERT:?Set VAULT_CACERT to the trusted CA certificate path}"

echo "Vault status:"
vault status

echo
echo "Raft peer membership:"
vault operator raft list-peers
