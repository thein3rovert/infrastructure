# Vault owns all secret values, except the initial userpass bootstrap password
# passed in per-run via TF_VAR_userpass_password (never committed).

variable "userpass_password" {
  type      = string
  sensitive = true
}
