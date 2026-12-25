terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

resource "google_secret_manager_secret" "secret" {
  project   = var.project_id
  secret_id = var.secret_id

  labels = var.labels

  replication {
    auto {} # Single implicit location — stays within Always Free
  }

  # The tailscale key rotation job keeps its lock and tracking state in
  # annotations; Terraform must not strip them on the next apply.
  lifecycle {
    ignore_changes = [annotations]
  }
}

# Terraform seeds the first version only. After that the rotation job owns
# the value: a stale secret_data in tfvars once pushed a dead key over the
# rotated one (2026-12-13), breaking node re-auth.
resource "google_secret_manager_secret_version" "secret_version" {
  secret      = google_secret_manager_secret.secret.id
  secret_data = var.secret_data

  lifecycle {
    ignore_changes = [secret_data]
  }
}
