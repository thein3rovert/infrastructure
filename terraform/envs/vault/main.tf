module "vault" {
  source         = "../../modules/vault"
  proxmox_secret = var.proxmox_secret
}
