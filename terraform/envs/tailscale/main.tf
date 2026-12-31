resource "tailscale_acl" "tailnet" {
  acl = file("${path.module}/policy.hujson")

  # Import first (record live policy in state), then this stays as a
  # safety gate: apply refuses until it is flipped to false.
  overwrite_existing_content = true
}
