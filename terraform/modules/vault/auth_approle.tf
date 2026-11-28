resource "vault_auth_backend" "approle" {
  type = "approle"
  path = "approle"
}

resource "vault_approle_auth_backend_role" "terraform_dev" {
  backend        = vault_auth_backend.approle.path
  role_name      = "terraform-dev"
  token_policies = ["default", "proxmox-read"]
  token_ttl      = 3600
  token_max_ttl  = 86400
}

resource "vault_approle_auth_backend_role" "terraform_prod" {
  backend        = vault_auth_backend.approle.path
  role_name      = "terraform-prod"
  token_policies = ["default", "proxmox-read", "cloudflare-read", "uptime-read"]
  token_ttl      = 3600
  token_max_ttl  = 86400
}

resource "vault_approle_auth_backend_role" "terraform_vault_admin" {
  backend        = vault_auth_backend.approle.path
  role_name      = "terraform-vault-admin"
  token_policies = ["default", "admin"]
  token_ttl      = 3600
  token_max_ttl  = 86400
}
