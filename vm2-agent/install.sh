#!/usr/bin/env bash
# On vm2 as root:
#   export VAULT_ADDR=http://<vm1-ip>:8200
#   export ROLE_ID=... SECRET_ID=...        (printed by vm1: make creds)
#   sudo -E ./install.sh
set -euo pipefail
cd "$(dirname "$0")"
source ./config.sh
[ "$(id -u)" -eq 0 ] || { echo "Run as root: sudo -E ./install.sh"; exit 1; }
case "${VAULT_ADDR}" in *VM1_PRIVATE_IP*) echo "Set VAULT_ADDR first (export VAULT_ADDR=http://<vm1-ip>:8200)"; exit 1;; esac
: "${ROLE_ID:?export ROLE_ID first (from vm1: make creds)}"
: "${SECRET_ID:?export SECRET_ID first (from vm1: make creds)}"

echo "[1/7] Packages + Vault binary + reachability of vm1"
apt-get update -y && apt-get install -y curl gpg lsb-release sudo
if ! command -v vault >/dev/null; then
  curl -fsSL https://apt.releases.hashicorp.com/gpg | gpg --dearmor -o /usr/share/keyrings/hashicorp.gpg
  echo "deb [signed-by=/usr/share/keyrings/hashicorp.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" \
    > /etc/apt/sources.list.d/hashicorp.list
  apt-get update -y && apt-get install -y vault
fi
VAULT_BIN="$(command -v vault)"
SYSTEMCTL="$(command -v systemctl)"
code="$(curl -s -o /dev/null -w '%{http_code}' "${VAULT_ADDR}/v1/sys/health" || true)"
[ "$code" = "200" ] || { echo "Vault at ${VAULT_ADDR} not healthy (HTTP ${code}). Is it unsealed? Port 8200 open from vm2?"; exit 1; }

echo "[2/7] Users"
id vault-agent >/dev/null 2>&1 || useradd --system --no-create-home --shell /usr/sbin/nologin vault-agent
id "${APP_USER}" >/dev/null 2>&1 || useradd --system --no-create-home --shell /usr/sbin/nologin "${APP_USER}"

echo "[3/7] Credentials"
install -d -m 0750 -o root -g vault-agent /etc/vault-agent
printf '%s' "${ROLE_ID}"   > /etc/vault-agent/role_id
printf '%s' "${SECRET_ID}" > /etc/vault-agent/secret_id
chown vault-agent:vault-agent /etc/vault-agent/role_id /etc/vault-agent/secret_id
chmod 0600 /etc/vault-agent/role_id /etc/vault-agent/secret_id

echo "[4/7] Agent config + template"
sed -e "s|__VAULT_ADDR__|${VAULT_ADDR}|g" -e "s|__APP_NAME__|${APP_NAME}|g" -e "s|__SYSTEMCTL__|${SYSTEMCTL}|g" \
  files/config.hcl.tpl > /etc/vault-agent/config.hcl
sed -e "s|__SECRET_PATH__|${SECRET_PATH}|g" files/app.env.ctmpl > /etc/vault-agent/app.env.ctmpl
chown root:vault-agent /etc/vault-agent/config.hcl /etc/vault-agent/app.env.ctmpl
chmod 0640 /etc/vault-agent/config.hcl /etc/vault-agent/app.env.ctmpl

echo "[5/7] Sudoers (agent may only try-restart the app)"
echo "vault-agent ALL=(root) NOPASSWD: ${SYSTEMCTL} try-restart --no-block ${APP_NAME}.service" > /etc/sudoers.d/vault-agent
chmod 0440 /etc/sudoers.d/vault-agent
visudo -cf /etc/sudoers.d/vault-agent >/dev/null

echo "[6/7] App + systemd units"
install -m 0755 app/my-app.sh "/usr/local/bin/${APP_NAME}"
sed "s|/usr/bin/vault agent|${VAULT_BIN} agent|" files/vault-agent.service > /etc/systemd/system/vault-agent.service
sed -e "s|__APP_NAME__|${APP_NAME}|g" -e "s|__APP_USER__|${APP_USER}|g" \
  files/app.service > "/etc/systemd/system/${APP_NAME}.service"

echo "[7/7] Enable + start"
systemctl daemon-reload
systemctl enable --now vault-agent.service "${APP_NAME}.service"
echo "Done."
