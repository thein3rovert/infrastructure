# ====================================
#       UPTIME KUMA | monitors as code
# ====================================
# Credentials: secret/uptime-kuma (username/password) plus secret/database key postgres_uptime-sa (full conn string).
# Admin login — no scoped tokens exist, so keep it all in Vault, never in git.

data "vault_kv_secret_v2" "uptime_kuma" {
  mount = "secret"
  name  = "uptime-kuma"
}

data "vault_kv_secret_v2" "database" {
  mount = "secret"
  name  = "database"
}

locals {
  kuma_username = data.vault_kv_secret_v2.uptime_kuma.data["username"]
  kuma_password = data.vault_kv_secret_v2.uptime_kuma.data["password"]
  kuma_pg_conn  = data.vault_kv_secret_v2.database.data["postgres_uptime-sa"]
}

provider "uptimekuma" {
  endpoint = "https://uptime-kuma.thein3rovert.dev"
  username = local.kuma_username
  password = local.kuma_password
  timeout  = "2m"
}

module "uptimekuma" {
  source = "../../modules/uptimekuma/monitors"

  http_monitors = {
    blog = {
      url                        = "https://blog.thein3rovert.dev"
      interval                   = 60
      timeout                    = 48
      method                     = "GET"
      accepted_status_codes      = ["200-299"]
      expiry_notification        = true
      domain_expiry_notification = true
      max_retries                = 5
      retry_interval             = 20
      notification_ids           = [1]
      tags                       = [{ tag_id = 2, value = "web" }]
    }
    garage = {
      url                        = "https://s3.thein3rovert.dev"
      interval                   = 60
      timeout                    = 48
      method                     = "GET"
      accepted_status_codes      = ["400-499"]
      expiry_notification        = true
      domain_expiry_notification = true
      ignore_tls                 = true
      max_retries                = 0
      retry_interval             = 60
      notification_ids           = [1]
      tags                       = [{ tag_id = 2, value = "s3" }]
    }

    # Kestra on marcus: each component serves /health on its own port over
    # Tailscale. 200 = UP, 503 = DOWN, refused/timeout = hung JVM. The podman
    # health check kills and restarts a stuck component; these alert if it
    # keeps failing.
    kestra-webserver = {
      url                   = "http://100.94.20.21:8081/health"
      description           = "Kestra webserver /health (marcus)"
      interval              = 60
      timeout               = 30
      accepted_status_codes = ["200-299"]
      max_retries           = 3
      retry_interval        = 60
      notification_ids      = [1]
      tags                  = [{ tag_id = 2, value = "kestra" }]
    }
    kestra-controller = {
      url                   = "http://100.94.20.21:8091/health"
      description           = "Kestra controller /health (marcus)"
      interval              = 60
      timeout               = 30
      accepted_status_codes = ["200-299"]
      max_retries           = 3
      retry_interval        = 60
      notification_ids      = [1]
      tags                  = [{ tag_id = 2, value = "kestra" }]
    }
    kestra-executor = {
      url                   = "http://100.94.20.21:8092/health"
      description           = "Kestra executor /health (marcus)"
      interval              = 60
      timeout               = 30
      accepted_status_codes = ["200-299"]
      max_retries           = 3
      retry_interval        = 60
      notification_ids      = [1]
      tags                  = [{ tag_id = 2, value = "kestra" }]
    }
    kestra-scheduler = {
      url                   = "http://100.94.20.21:8093/health"
      description           = "Kestra scheduler /health (marcus)"
      interval              = 60
      timeout               = 30
      accepted_status_codes = ["200-299"]
      max_retries           = 3
      retry_interval        = 60
      notification_ids      = [1]
      tags                  = [{ tag_id = 2, value = "kestra" }]
    }
  }

  ping_monitors = {
    emily = {
      hostname         = "100.105.217.77"
      interval         = 30
      timeout          = 24
      max_retries      = 0
      retry_interval   = 30
      notification_ids = [1]
      tags             = [{ tag_id = 4, value = "management" }, { tag_id = 9 }]
    }
    finn = {
      hostname         = "100.91.36.84"
      interval         = 60
      timeout          = 48
      max_retries      = 0
      retry_interval   = 60
      notification_ids = [1]
      tags             = [{ tag_id = 4 }, { tag_id = 8, value = "proxmox" }]
    }
    marcus = {
      hostname         = "100.94.20.21"
      interval         = 60
      timeout          = 48
      description      = "HP pavilon node"
      max_retries      = 0
      retry_interval   = 60
      notification_ids = [1]
      tags             = [{ tag_id = 4 }, { tag_id = 9 }]
    }
    lincoln = {
      hostname         = "100.87.231.18"
      interval         = 60
      timeout          = 48
      max_retries      = 0
      retry_interval   = 60
      notification_ids = [1]
      tags             = [{ tag_id = 4 }, { tag_id = 7 }, { tag_id = 11 }]
    }
    octavia = {
      hostname         = "100.106.96.97"
      interval         = 60
      timeout          = 48
      max_retries      = 0
      retry_interval   = 60
      notification_ids = [1]
      tags             = [{ tag_id = 7, value = "incus" }, { tag_id = 4 }, { tag_id = 11 }]
    }
    github-runner = {
      hostname       = "100.87.59.51"
      interval       = 60
      timeout        = 48
      max_retries    = 0
      retry_interval = 60
      tags           = [{ tag_id = 4 }, { tag_id = 6 }, { tag_id = 8, value = "proxmox" }]
    }
    raven = {
      hostname         = "100.123.5.107"
      interval         = 60
      timeout          = 48
      description      = "Control Plane 2"
      max_retries      = 0
      retry_interval   = 60
      notification_ids = [1]
      tags             = [{ tag_id = 4 }, { tag_id = 7 }, { tag_id = 11 }]
    }
  }

  dns_monitors = {
    dns = {
      hostname                   = "ad-guard.l.thein3rovert.com"
      dns_resolve_server         = "100.91.36.84"
      dns_resolve_type           = "A"
      port                       = 53
      interval                   = 60
      description                = "Monitors my intenal ip-address"
      domain_expiry_notification = true
      max_retries                = 0
      retry_interval             = 60
      notification_ids           = [2]
      tags                       = [{ tag_id = 1 }]
    }
  }

  tcp_monitors = {}

  postgres_monitors = {
    postgresql = {
      connection_string = local.kuma_pg_conn
      query             = "SELECT 1"
      interval          = 60
      max_retries       = 3
      retry_interval    = 60
      notification_ids  = [1]
      tags              = [{ tag_id = 2, value = "database" }]
    }
  }
}
