ui = true

api_addr = "https://host.k3d.internal:8200"
cluster_addr = "https://127.0.0.1:8201"

log_level = "info"

storage "raft" {
  path = "/openbao/file"
  node_id = "openbao-01"
}

listener "tcp" {
  address = "0.0.0.0:8200"
  cluster_address = "0.0.0.0:3201"
  
  tls_disable = false
  tls_cert_file = "/openbao/tls/tls.crt"
  tls_key_file = "/openbao/tls/tls.key"
  tls_min_version = "tls12"
}

audit "file" "file" {
  description = "Persistent OpenBao audit logs"

  options {
    file_path = "/openbao/logs/audit.log"
    mode = "0600"
  }
}
