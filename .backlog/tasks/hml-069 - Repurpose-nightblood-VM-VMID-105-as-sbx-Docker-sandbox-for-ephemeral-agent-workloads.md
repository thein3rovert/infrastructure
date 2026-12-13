---
id: HML-069
title: >-
  Repurpose nightblood VM (VMID 105) as sbx Docker sandbox for ephemeral agent
  workloads
status: To Do
assignee: []
created_date: '2026-12-13 02:33'
updated_date: '2026-12-13 02:58'
labels:
  - terraform
  - docker
  - infra
dependencies: []
references:
  - terraform/envs/prod/locals.tf
ordinal: 91000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->

nightblood is an idle Ubuntu NFS VM (share ~empty, 2.1MB, data disk usage 1%) being retired. Repurpose it as sbx, a Docker sandbox for ephemeral agent workloads.

Terraform entry already drafted in terraform/envs/prod/locals.tf: nightblood -> sbx, VMID 105 reused, clone ubuntu-22.04-cloud, 2 cores, 4096MB RAM, 30G disk on local-lvm, KVM + agent enabled, tags docker/sandbox/ephemeral/agent/ubuntu, description: Docker sandbox VM for ephemeral agent workloads.

100GB LVM_MAIN data disk DROPPED entirely - nothing to preserve.

<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Terraform fmt + validate pass (done by Hermes)
- [ ] #2 User runs plan/apply; destroy + recreate of VM 105 expected
- [ ] #3 VM boots on thein3rovert node .50 with 192.168.0.105
- [ ] #4 Docker installed; hello-world and ephemeral container run + cleanup verified
- [ ] #5 Tailscale joined
- [ ] #6 No NFS server running anymore
- [ ] #7 Docker prune timer/cleanup decided
- [ ] #8 Ansible provisioning (playbooks repo task PLB-014) applies docker-sandbox + tailscale to sbx, and the ephemeral tailcat agent-access layer is verified (per-task key, address dies when task ends)
<!-- AC:END -->
