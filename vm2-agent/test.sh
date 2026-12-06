#!/usr/bin/env bash
# Shows KEYS only, never values.  sudo -E ./test.sh
set -uo pipefail
cd "$(dirname "$0")"
source ./config.sh
fail=0
ok()  { echo "PASS  $*"; }
bad() { echo "FAIL  $*"; fail=1; }

code="$(curl -s -o /dev/null -w '%{http_code}' "${VAULT_ADDR}/v1/sys/health" || true)"
[ "$code" = "200" ] && ok "vm1 Vault reachable and unsealed" || bad "Vault health HTTP ${code}"
systemctl is-active --quiet vault-agent && ok "vault-agent running" || bad "vault-agent not running"
systemctl is-active --quiet "${APP_NAME}" && ok "${APP_NAME} running" || bad "${APP_NAME} not running"

if [ -s /run/vault-agent/app.env ]; then
  ok "app.env rendered (/run = tmpfs, memory only)"
  echo "      keys: $(cut -d= -f1 /run/vault-agent/app.env | grep -v '^$' | tr '\n' ' ')"
else
  bad "app.env missing or empty"
fi

for f in /etc/vault-agent/role_id /etc/vault-agent/secret_id; do
  [ "$(stat -c '%a %U' "$f")" = "600 vault-agent" ] && ok "$f perms 600 vault-agent" || bad "$f perms/owner wrong"
done
[ "$(stat -c '%a' /run/vault-agent/app.env 2>/dev/null)" = "600" ] && ok "app.env perms 600" || bad "app.env perms wrong"
[ -e /run/vault-agent/token ] && bad "token file exists (should not)" || ok "no token file on disk"

echo "app last (re)started: $(systemctl show -p ActiveEnterTimestamp --value "${APP_NAME}")"
echo "--- app log ---"
journalctl -u "${APP_NAME}" -n 6 --no-pager -o cat
exit $fail
