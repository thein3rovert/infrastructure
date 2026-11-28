resource "vault_policy" "proxmox_read" {
  name   = "proxmox-read"
  policy = <<EOT
path "secret/data/proxmox" {
  capabilities = ["read"]
}
EOT
}

resource "vault_policy" "rotation_reader" {
  name   = "rotation-reader"
  policy = <<EOT
path "secret/data/gpc/*" { capabilities = ["read"] }
path "secret/data/gcp/*" { capabilities = ["read"] }
path "secret/data/ssh" { capabilities = ["read"] }
path "secret/data/ansible" { capabilities = ["read"] }
path "secret/data/discord/*" { capabilities = ["read"] }
path "secret/data/kestra/*" { capabilities = ["read"] }
path "secret/metadata/gpc/*" { capabilities = ["read", "list"] }
path "secret/metadata/gcp/*" { capabilities = ["read", "list"] }
path "secret/metadata/ssh" { capabilities = ["read"] }
path "secret/metadata/ansible" { capabilities = ["read"] }
path "secret/metadata/discord/*" { capabilities = ["read", "list"] }
path "secret/metadata/kestra/*" { capabilities = ["read", "list"] }
EOT
}

resource "vault_policy" "rotation_writer" {
  name   = "rotation-writer"
  policy = <<EOT
path "secret/data/gcp/*" {
  capabilities = ["create", "read", "update"]
}
path "secret/metadata/gcp/*" {
  capabilities = ["read", "list"]
}
EOT
}

resource "vault_policy" "cloudflare_read" {
  name   = "cloudflare-read"
  policy = <<EOT
path "secret/data/cloudflare" {
  capabilities = ["read"]
}
EOT
}

resource "vault_policy" "uptime_read" {
  name   = "uptime-read"
  policy = <<EOT
path "secret/data/uptime-kuma" {
  capabilities = ["read"]
}
path "secret/data/database" {
  capabilities = ["read"]
}
EOT
}

resource "vault_policy" "admin" {
  name   = "admin"
  policy = <<EOT
path "*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}
EOT
}
