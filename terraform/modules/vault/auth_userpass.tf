resource "vault_auth_backend" "userpass" {
  path = "userpass"
  type = "userpass"

  tune {
    listing_visibility = "unauth"
  }
}

resource "vault_generic_endpoint" "user_thein3rovert" {
  path         = "auth/userpass/users/thein3rovert"
  disable_read = true
  data_json = jsonencode({
    password = var.userpass_password
    policies = ["admin"]
  })

  depends_on = [vault_auth_backend.userpass]
}
