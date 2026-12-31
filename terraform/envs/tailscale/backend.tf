terraform {
  backend "gcs" {
    bucket = "iv3-infra-us-prod"
    prefix = "terraform-state/tailscale"
  }
}
