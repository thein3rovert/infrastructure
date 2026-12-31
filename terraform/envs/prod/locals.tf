# ====================================
#       SHARED INVENTORY (prod)
# ====================================
# VMID doubles as the IP octet (192.168.0.<vmid>).
# VMIDs in use: 51 finn, 101 becca, 102 trikru, 103 roan, 104 emori,
#               105 nightblood (Docker sbx CLI sandbox host), 106 zeke, 107 monty, 108 jasper (agent-runner LXC),
#               111 raven, 112 lincoln, 113 octavia, 114 indra, 120 github-runner.
# Free: 109, 110 ...
locals {
  nixos_lxc_template = "local:vztmpl/nixos-image-lxc-proxmox-26.05.20251205.f61125a-x86_64-linux.tar.xz"

  lxc_containers = {
    becca = {
      vmid            = 101
      os_type         = "ubuntu"
      ostemplate      = "local:vztmpl/ubuntu-22.04-standard_22.04-1_amd64.tar.zst"
      cores           = 1
      memory          = 1024
      swap            = 512
      disk_size       = "3G"
      storage         = var.rootfs_storage
      target_node     = var.target_node
      proxmox_host_ip = var.proxmox_host_ip
      extra_tags      = ["vault"]
      enable_fuse     = false
    }
    trikru = {
      vmid            = 102
      os_type         = "ubuntu"
      ostemplate      = var.ostemplate
      cores           = 2
      memory          = 4096
      swap            = 512
      disk_size       = "20G"
      storage         = "LVM_MAIN"
      target_node     = var.target_node
      proxmox_host_ip = var.proxmox_host_ip
      extra_tags      = ["obsidian", "knowledge-base"]
      enable_fuse     = false
    }
    roan = {
      vmid            = 103
      os_type         = "nixos"
      ostemplate      = local.nixos_lxc_template
      cores           = 2
      memory          = 2048
      swap            = 1024
      disk_size       = "20G"
      storage         = var.rootfs_storage
      target_node     = var.proxmox_placements["app_container"]
      proxmox_host_ip = var.proxmox_nodes[var.proxmox_placements["app_container"]].host_ip
      extra_tags      = ["apps", "podman"]
      enable_fuse     = true
    }
    zeke = {
      vmid            = 106
      os_type         = "nixos"
      ostemplate      = local.nixos_lxc_template
      cores           = 1
      memory          = 1024
      swap            = 512
      disk_size       = "10G"
      storage         = "local-lvm"
      target_node     = "mount-weather"
      proxmox_host_ip = var.proxmox_nodes["mount-weather"].host_ip
      extra_tags      = ["dns", "podman"]
      enable_fuse     = false
    }
    monty = {
      vmid            = 107
      os_type         = "nixos"
      ostemplate      = local.nixos_lxc_template
      cores           = 2
      memory          = 2048
      swap            = 1024
      disk_size       = "20G"
      storage         = "local-lvm"
      target_node     = "mount-weather"
      proxmox_host_ip = var.proxmox_nodes["mount-weather"].host_ip
      extra_tags      = ["n8n", "automation", "podman"]
      # NOTE: token API user can't set fuse=1 (root@pam only);
      # zeke/emori run podman fine without it (HML-061)
      enable_fuse = false
    }
    jasper = {
      vmid            = 108
      os_type         = "ubuntu"
      ostemplate      = "local:vztmpl/ubuntu-22.04-standard_22.04-1_amd64.tar.zst"
      cores           = 2
      memory          = 2048
      swap            = 1024
      disk_size       = "20G"
      storage         = "local-lvm"
      target_node     = "mount-weather"
      proxmox_host_ip = var.proxmox_nodes["mount-weather"].host_ip
      extra_tags      = ["agent-runner", "openshell", "github-actions"]
      # NOTE: token API user can't set fuse=1 (root@pam only), same as monty/zeke.
      # Ubuntu template must exist in mount-weather template cache before apply.
      enable_fuse = false
    }
    github-runner = {
      vmid            = 120
      os_type         = "ubuntu"
      ostemplate      = var.ostemplate
      cores           = 2
      memory          = 4096
      swap            = 2048
      disk_size       = "100G"
      storage         = "LVM_MAIN"
      target_node     = var.target_node
      proxmox_host_ip = var.proxmox_host_ip
      extra_tags      = ["github-runner", "ci"]
      enable_fuse     = false
    }
    emori = {
      vmid            = 104
      os_type         = "nixos"
      ostemplate      = local.nixos_lxc_template
      cores           = 2
      memory          = 4096
      swap            = 1024
      disk_size       = "60G"
      storage         = "local-lvm"
      target_node     = "mount-weather"
      proxmox_host_ip = var.proxmox_nodes["mount-weather"].host_ip
      extra_tags      = ["emori", "forgejo-runner", "ci"]
      enable_fuse     = false
    }
  }

  proxmox_vms = {
    raven = {
      vmid           = 111
      hostname       = "Raven" # keep capital: matches live state, rename needs recreate
      clone_template = "ubuntu-22.04-cloud"
      kvm_enabled    = true
      agent_enabled  = true
      cores          = 2
      memory         = 4096
      disk_size      = "30G"
      extra_tags     = ["k3s", "ubuntu"]
      description    = "k3s Server Control Plane"
    }
    lincoln = {
      vmid           = 112
      clone_template = "ubuntu-22.04-cloud"
      kvm_enabled    = true
      agent_enabled  = true
      cores          = 2
      memory         = 4096
      disk_size      = "30G"
      extra_tags     = ["k3s", "ubuntu"]
      description    = "k3s Server Control Plane"
    }
    octavia = {
      vmid           = 113
      clone_template = "ubuntu-22.04-cloud"
      kvm_enabled    = true
      agent_enabled  = true
      cores          = 2
      memory         = 4096
      disk_size      = "30G"
      extra_tags     = ["k3s", "ubuntu"]
      description    = "k3s Server Control Plane - replacement for marcus incus VM (HML-045)\nNOTE: ubuntu-22.04-cloud template must exist on mount-weather (currently only on thein3rovert) - copy before apply"
    }
    indra = {
      vmid           = 114
      clone_template = "ubuntu-22.04-cloud"
      kvm_enabled    = true
      agent_enabled  = true
      cores          = 2
      memory         = 4096
      disk_size      = "20G"
      extra_tags     = ["kestra", "worker", "docker"]
      description    = "Kestra persistent worker with Docker for ephemeral CI jobs"
    }
    # Key IS the hostname (proxmox_vm.tf: hostname = try(each.value.hostname, each.key)) — no hostname field needed.
    # clone_template stays ubuntu-22.04-cloud for now; live VM upgraded in-guest 22.04 -> 24.04 (Dec 2026).
    nightblood = {
      vmid           = 105 # reuses former nightblood VMID
      clone_template = "ubuntu-22.04-cloud"
      kvm_enabled    = true
      agent_enabled  = true
      cores          = 2
      memory         = 4096
      disk_size      = "30G"
      extra_tags     = ["docker", "sandbox", "ephemeral", "agent", "ubuntu"]
      description    = "Docker sbx CLI sandbox host for ephemeral agent workloads (VM renamed sbx -> nightblood Dec 2026; plain Docker removed, Docker Sandboxes CLI used)"
    }
  }
}
