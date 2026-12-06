#!/usr/bin/env bash
# Run again after every vm1 reboot / container restart (Vault starts sealed).
cd "$(dirname "$0")"
source ./lib.sh
[ -n "${UNSEAL_KEY:-}" ] || { echo "No .vault-init found. Run ./01-init.sh first."; exit 1; }
v operator unseal "$UNSEAL_KEY" | grep -E 'Sealed|Initialized'
