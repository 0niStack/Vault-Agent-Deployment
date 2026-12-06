#!/usr/bin/env bash
# Swap in a new secret_id (from vm1: make creds). sudo -E ./set-secret-id.sh
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "Run as root: sudo -E ./set-secret-id.sh"; exit 1; }
: "${SECRET_ID:?export SECRET_ID first (from vm1: make creds)}"
tmp="$(mktemp /etc/vault-agent/.secret_id.XXXXXX)"
printf '%s' "${SECRET_ID}" > "$tmp"
chown vault-agent:vault-agent "$tmp"
chmod 0600 "$tmp"
mv -f "$tmp" /etc/vault-agent/secret_id
echo "secret_id replaced (agent uses it on next re-auth)."
