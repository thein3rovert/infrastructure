---
id: HML-045
title: Migrate k3s-server from Marcus to mount-weather (octavia)
status: In Progress
assignee: []
created_date: '2026-10-17 18:23'
updated_date: '2026-10-17 19:04'
labels:
  - k3s
  - proxmox
  - migration
dependencies: []
references:
  - terraform/envs/prod/main.tf
priority: high
type: task
ordinal: 60000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Migrate kubenetest control plane from Marcus Incus VM (k3s-server, 4vCPU/4GB overcommitted on 2-core/7.4GB host) to new Proxmox VM octavia (VMID 113, 192.168.0.113) on mount-weather (192.168.0.20, 7.6GB, load 0.12). New VM spec: 2 cores / 4096MB / 30G local-lvm, ubuntu-22.04-cloud template (needs copy from thein3rovert node), QEMU agent enabled. Join to existing 189d-old v1.34.6+k3s1 cluster (Raven, lincoln), let etcd sync, then drain/delete k3s-server.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 octavia VM provisioned via Terraform on mount-weather
- [ ] #2 octavia joined as control-plane/etcd and Ready
- [ ] #3 k3s-server drained and removed, cluster healthy
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. Add k3s_control_plane_03 module (octavia, VMID 113, mount-weather) to terraform/envs/prod/main.tf
2. Ensure ubuntu-22.04-cloud template exists on mount-weather (copy from thein3rovert if needed)
3. terraform plan/apply, verify octavia Ready
4. Join octavia to k3s cluster, let etcd sync
5. Drain/delete k3s-server (Marcus Incus VM), verify cluster healthy
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
## Investigation - Marcus (overcommitted)
- ssh marcus: hostname, uptime, free -h (7.4GB total, 1.2GB avail), lscpu (2c/4t i3-1115G4), df -h, incus list
- incus config show k3s-server (limits.cpu 4, memory 4096MiB), incus exec free + kubectl get nodes (189d v1.34.6+k3s1: k3s-server, lincoln, raven), ps aux (qemu 54% + kestra java 18%)

## Proxmox discovery
- cat ~/.ssh/config, tailscale status, probed becca/roan/zeke/trikru/nightblood/lincoln/raven/finn for pveversion/qm
- grep proxmox in nixos-config, found ~/.proxmox_api_secrets (10.10.10.8 stale), hosts show LXC (proxmox-lxc)
- User gave .50 (finn was 192.168.0.51 LXC, not PVE). Checked root@192.168.0.50: pve 9.2.11, 23GB RAM (11GB avail), 4x i5-7400T, cluster iv3-homelab (.50 + .20), VMs 105/111/112, CTs 100/101/102/120, load 0.69
- Checked mount-weather .20: 7.6GB (4.4 avail), 4x i5-6500T, load 0.12, only CTs 103/106, no VMs
- qm config 111/112: 2 cores / 4096MB. Proxmox shows red = balloon 0 (locks full 4GB); inside Raven 2.0GB used + 1.6GB avail, so 4GB ok

## Terraform (terraform/envs/prod/main.tf)
- Added module.k3s_control_plane_03: octavia, vmid 113, 2 cores/4096MB/30G local-lvm, target mount-weather initially, ip 192.168.0.113, extra_tags k3s/ubuntu
- terraform validate OK; plan 1 to add

## Templates (VMID cluster-wide unique, local-lvm local-only)
- mount-weather had no images/9001.conf. Downloaded jammy-server-cloudimg-amd64.img (697MB), qm create 9001 failed (exists on thein3rovert) -> created 9002 --name ubuntu-22.04-cloud, importdisk, set scsi0/cloudinit/boot/agent, resize 20G, qm template 9002
- Apply with clone=9002 failed (lookup by name). Renamed: qm set 9002 --name ubuntu-22.04-mw, set clone_template=ubuntu-22.04-mw
- Apply on mount-weather failed: KVM not available (/dev/kvm missing, no vmx) -> VT-x off in BIOS. Switched octavia to var.target_node (thein3rovert), cleaned failed 113 on mw (qm destroy 113)
- Apply on .50 failed: clone failed no such LV pve/base-9001-disk-0 (template broken, only base-9000 exists). Rebuilt: qm destroy 9001; wget jammy.img; qm create 9001 --name ubuntu-22.04-cloud --memory 2048 --cores 2 --net0 virtio,bridge=vmbr0 --scsihw virtio-scsi-pci --serial0 socket --vga serial0; qm importdisk 9001 jammy.img local-lvm; qm set + resize 20G + template. Set clone_template back to ubuntu-22.04-cloud. Apply OK, 113 running .113

## Tailscale via ansible (~/Documents/project/playbooks)
- Added octavia to inventory/production.yml k3s_nodes (ansible_host 192.168.0.113, user root, roles tailscale/ping/backups/prometheus)
- just run-host tailscale octavia (ok=9 changed=1) -> tailscale ip 100.106.96.97

## k3s join
- TOKEN=$(ssh raven sudo cat /var/lib/rancher/k3s/server/node-token); Raven config /etc/rancher/k3s/config.yaml has flannel-iface: tailscale0
- On octavia: mkdir /etc/rancher/k3s, echo flannel-iface tailscale0, curl get.k3s.io INSTALL_K3S_VERSION=v1.34.6+k3s1 K3S_TOKEN sh -s - server --server https://192.168.0.111:6443 --tls-san .113/..97 -> failed cert valid for 100.123.5.107 etc not 192.168.0.111
- Fixed: sed -i s|192.168.0.111|100.123.5.107| /etc/systemd/system/k3s.service; daemon-reload; restart -> active, joined (Ready control-plane,etcd)

## Decommission k3s-server
- ssh raven: sudo kubectl drain k3s-server --ignore-daemonsets --delete-emptydir-data (longhorn PDB retry, then drained); sudo k3s etcd-snapshot save
- sudo kubectl delete node k3s-server -> nodes: lincoln/octavia/raven Ready
- ssh marcus incus stop k3s-server -> timed out, needs follow-up to free Marcus RAM
<!-- SECTION:NOTES:END -->
