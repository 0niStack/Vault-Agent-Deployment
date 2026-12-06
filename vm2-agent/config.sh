#!/usr/bin/env bash
# Settings for vm2. Set VAULT_ADDR to vm1:  export VAULT_ADDR=http://<vm1-ip>:8200
export VAULT_ADDR="${VAULT_ADDR:-http://VM1_PRIVATE_IP:8200}"
APP_NAME="my-app"
APP_USER="my-app"
SECRET_PATH="my-app"     # must match vm1 (secret/my-app)
