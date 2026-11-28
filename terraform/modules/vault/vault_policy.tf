resource "vault_policy" "proxmox_read" {
  name   = "proxmox-read"
  policy = <<EOT
path "secret/data/proxmox" {
  capabilities = ["read"]
}
EOT
}
