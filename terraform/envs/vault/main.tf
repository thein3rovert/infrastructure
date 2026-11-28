module "vault" {
  source = "../../modules/vault"

  userpass_password = var.userpass_password
}
