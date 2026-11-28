resources "vault_kv_secret_v2" "proxmox" {
  mount = vault_mount.secret.path
  name = "proxmox"
  data_json = jsonencode(var.promox_secrets)
}
