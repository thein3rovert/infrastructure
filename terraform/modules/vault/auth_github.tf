resource "vault_auth_backend" "github" {
  path = "github"
  type = "github"

  tune {
    listing_visibility = "unauth"
  }
}

resource "vault_github_auth_backend" "github" {
  path         = vault_auth_backend.github.path
  organization = "thein3rovert"
}

resource "vault_generic_endpoint" "github_user_admin" {
  path         = "auth/github/map/users/thein3rovert"
  disable_read = true
  data_json    = jsonencode({ value = "admin" })
}
