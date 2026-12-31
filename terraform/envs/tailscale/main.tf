resource "tailscale_acl" "tailnet" {
  acl = file("${path.module}/policy.hujson")

  # Import first (record live policy in state), then this stays as a
  # safety gate: apply refuses until it is flipped to false.
  overwrite_existing_content = true
}

data "tailscale_device" "openshell" {
  name = "openshell.tailf87228.ts.net"
}

data "tailscale_device" "jasper" {
  name = "jasper.tailf87228.ts.net"
}

resource "tailscale_device_tags" "openshell" {
  device_id = data.tailscale_device.openshell.node_id
  tags      = ["tag:agent"]
}

resource "tailscale_device_tags" "jasper" {
  device_id = data.tailscale_device.jasper.node_id
  tags      = ["tag:agent"]
}
