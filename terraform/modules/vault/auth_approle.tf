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

# Kestra logs in at the start of every task that needs Vault, so no
# long-lived token sits in Kestra KV waiting to expire (it did, 2026-11-26).
# The SecretID lives in Kestra KV (namespace ops). Tasks run on the Kestra
# worker indra (100.83.211.40); marcus (100.94.20.21) hosts the other Kestra
# components. Login and tokens are bound to those two Tailscale IPs. Tokens
# last an hour, longer than any task.
resource "vault_approle_auth_backend_role" "kestra" {
  backend               = vault_auth_backend.approle.path
  role_name             = "kestra"
  token_policies        = ["default", "kestra-reader"]
  token_ttl             = 3600
  token_max_ttl         = 3600
  token_bound_cidrs     = ["100.94.20.21/32", "100.83.211.40/32"]
  secret_id_bound_cidrs = ["100.94.20.21/32", "100.83.211.40/32"]
  secret_id_ttl         = 0
  secret_id_num_uses    = 0
}
