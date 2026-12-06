# vault-agent-systemd

- **vm1**: Vault server in Docker
- **vm2**: Vault Agent (AppRole) + systemd app, secrets rendered to `/run` (memory only)

```
vault-agent-systemd/
├── vm1-vault/   # Docker Vault + init/unseal/setup/creds
└── vm2-agent/   # agent, template, systemd units, sample app
```

Open **TCP 8200** on vm1 for vm2 only (firewall / security group).

---

## vm1 (Vault in Docker)

```bash
# Docker (skip if installed)
curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker $USER && newgrp docker

cd vault-agent-systemd/vm1-vault

# optional: only allow vm2's IP to use the AppRole
export BIND_CIDRS="<vm2-ip>/32"

make up        # start Vault
make init      # init + unseal (first time)
make setup     # KV secret, policy, AppRole
make creds     # prints ROLE_ID and SECRET_ID  -> copy the 2 export lines
```

After a vm1 reboot: `make up && make unseal`

---

## vm2 (Agent)

Paste the 2 lines from `make creds` and set vm1's IP:

```bash
cd vault-agent-systemd/vm2-agent

export VAULT_ADDR=http://<vm1-ip>:8200
export ROLE_ID=<from vm1>
export SECRET_ID=<from vm1>

make install
make test
```

---

## Test secret refresh

```bash
# vm1
make change-secret

# vm2 (wait ~1-2 min, app restarts by itself)
make test
make logs
```

## Rotate secret_id

```bash
# vm1
make creds            # copy the SECRET_ID line

# vm2
export SECRET_ID=<new>
make set-secret-id
```

Do it before `SECRET_ID_TTL` (720h) expires.

## Useful

```bash
# vm1
make logs | make down
docker exec -e VAULT_ADDR=http://127.0.0.1:8200 vault vault status

# vm2
make status
make logs
```

## Notes

- `vm1-vault/.vault-init` has the unseal key + root token (lab, 1 share). Back it up, keep it private, never commit it. Production: more key shares, auto-unseal, no root token use.
- Plain HTTP between vm1 and vm2 is lab only. Enable TLS in `vm1-vault/config/vault.hcl` and use `https://` for `VAULT_ADDR`.
- Replace `vm2-agent/app/my-app.sh` with your real binary.
