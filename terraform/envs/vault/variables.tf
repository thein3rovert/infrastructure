variable "vault_address" {
  type = string
}

variable "approle_role_id" {
  type = string
}

variable "approle_secret_id" {
  type      = string
  sensitive = true
}
