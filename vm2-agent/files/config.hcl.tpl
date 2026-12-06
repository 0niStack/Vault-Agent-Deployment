vault {
  address = "__VAULT_ADDR__"
}

auto_auth {
  method "approle" {
    config = {
      role_id_file_path                   = "/etc/vault-agent/role_id"
      secret_id_file_path                 = "/etc/vault-agent/secret_id"
      remove_secret_id_file_after_reading = false
    }
  }
  # No token sink on purpose: no live token is written to disk.
}

template_config {
  static_secret_render_interval = "1m"
}

template {
  source      = "/etc/vault-agent/app.env.ctmpl"
  destination = "/run/vault-agent/app.env"
  perms       = "0600"
  command     = "sudo __SYSTEMCTL__ try-restart --no-block __APP_NAME__.service"
}
