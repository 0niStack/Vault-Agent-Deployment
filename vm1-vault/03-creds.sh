#!/usr/bin/env bash
# Prints ROLE_ID + a NEW SECRET_ID as export lines to paste on vm2.
# Run again any time you want to rotate the secret_id.
cd "$(dirname "$0")"
source ./lib.sh
[ -n "${ROOT_TOKEN:-}" ] || { echo "Run ./01-init.sh first." >&2; exit 1; }

echo "export ROLE_ID=$(v read -field=role_id "auth/approle/role/${APP_NAME}/role-id")"
echo "export SECRET_ID=$(v write -f -field=secret_id "auth/approle/role/${APP_NAME}/secret-id")"
