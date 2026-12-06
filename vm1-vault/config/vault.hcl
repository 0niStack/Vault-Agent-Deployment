ui = true

storage "file" {
  path = "/vault/file"
}

# LAB ONLY: plain HTTP. For production enable TLS (tls_cert_file / tls_key_file).
listener "tcp" {
  address     = "0.0.0.0:8200"
  tls_disable = 1
}
