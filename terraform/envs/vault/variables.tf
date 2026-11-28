variable "vault_address" {
  type = string
}

variable "vault_token" {
  type = string
}

variable "proxmox_secret" {
  type      = map(string)
  sensitive = true
}
