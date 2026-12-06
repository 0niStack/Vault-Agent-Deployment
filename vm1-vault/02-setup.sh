#!/usr/bin/env bash
# KV v2 + secret + policy + AppRole
cd "$(dirname "$0")"
source ./lib.sh
[ -n "${ROOT_TOKEN:-}" ] || { echo "Run ./01-init.sh first."; exit 1; }

echo "[1/4] KV v2 engine"
v secrets list -format=json | grep -q '"secret/"' || v secrets enable -path=secret kv-v2

echo "[2/4] Secret (change the values!)"
v kv put "secret/${SECRET_PATH}" db_password="change-me-db" api_key="change-me-api" >/dev/null

echo "[3/4] Policy"
v policy write "${APP_NAME}-policy" - <<EOF
path "secret/data/${SECRET_PATH}" {
  capabilities = ["read"]
}
EOF

echo "[4/4] AppRole"
v auth list -format=json | grep -q '"approle/"' || v auth enable approle
args=(token_ttl=10m token_max_ttl=30m "token_policies=${APP_NAME}-policy"
      "secret_id_ttl=${SECRET_ID_TTL}" secret_id_num_uses=0)
if [ -n "${BIND_CIDRS}" ]; then
  args+=("token_bind_cidrs=${BIND_CIDRS}" "secret_id_bound_cidrs=${BIND_CIDRS}")
fi
v write "auth/approle/role/${APP_NAME}" "${args[@]}"
echo "Done."
