#!/usr/bin/env bash
# Change the secret value to test auto-refresh + app restart on vm2.
cd "$(dirname "$0")"
source ./lib.sh
v kv put "secret/${SECRET_PATH}" db_password="rotated-$(date +%s)" api_key="change-me-api" >/dev/null
echo "Secret changed. vm2 re-renders within ~1 minute and restarts the app."
