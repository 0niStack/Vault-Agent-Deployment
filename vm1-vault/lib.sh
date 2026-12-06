#!/usr/bin/env bash
# Shared helpers (sourced). Run the scripts from vm1-vault/.
set -euo pipefail

CONTAINER="vault"
APP_NAME="${APP_NAME:-my-app}"
SECRET_PATH="${SECRET_PATH:-my-app}"
SECRET_ID_TTL="${SECRET_ID_TTL:-720h}"
BIND_CIDRS="${BIND_CIDRS:-}"        # e.g. "10.0.0.12/32" = vm2 only

# .vault-init holds UNSEAL_KEY and ROOT_TOKEN (created by 01-init.sh, lab use)
if [ -f .vault-init ]; then source ./.vault-init; fi

# run the vault CLI inside the container
v() {
  docker exec -i -e VAULT_ADDR=http://127.0.0.1:8200 -e VAULT_TOKEN="${ROOT_TOKEN:-}" "$CONTAINER" vault "$@"
}
