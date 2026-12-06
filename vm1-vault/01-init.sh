#!/usr/bin/env bash
# Initialize (first time only) and unseal Vault.
cd "$(dirname "$0")"
source ./lib.sh

echo "Waiting for Vault..."
rc=0
for _ in $(seq 1 30); do
  rc=0; v status >/dev/null 2>&1 || rc=$?
  [ "$rc" -ne 1 ] && break
  sleep 1
done
[ "$rc" -ne 1 ] || { echo "Vault not reachable. Check: docker logs vault"; exit 1; }

status="$(v status -format=json 2>/dev/null || true)"
if grep -q '"initialized": *true' <<<"$status"; then
  echo "Already initialized."
else
  echo "Initializing (1 key share, lab setting)..."
  out="$(v operator init -key-shares=1 -key-threshold=1)"
  umask 077
  {
    echo "UNSEAL_KEY=\"$(awk '/Unseal Key 1:/{print $NF}' <<<"$out")\""
    echo "ROOT_TOKEN=\"$(awk '/Initial Root Token:/{print $NF}' <<<"$out")\""
  } > .vault-init
  echo "Saved keys to vm1-vault/.vault-init (back it up, keep it private)."
fi

./unseal.sh
