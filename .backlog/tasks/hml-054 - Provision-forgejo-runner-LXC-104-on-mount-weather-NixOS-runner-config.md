---
id: HML-054
title: Provision forgejo-runner LXC 104 on mount-weather + NixOS runner config
status: In Progress
assignee: []
created_date: '2026-11-01 21:28'
updated_date: '2026-11-01 22:09'
labels: []
dependencies: []
ordinal: 72000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
New dedicated Proxmox LXC (vmid 104, 2 cores/4GB/60G local-lvm, NixOS) running gitea-actions-runner for Forgejo General CI. Terraform entry + hosts/forgejo-runner NixOS config + flake/colmena wiring. Token + secret-vault entries are manual follow-ups.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 terraform plan shows only the new LXC to add
- [ ] #2 hosts/forgejo-runner config wires docker + tailscale + forgejo-runner
- [ ] #3 flake colmena + nixosConfigurations include the new host
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. locals.tf: add forgejo-runner vmid 104 entry. 2. Scaffold hosts/forgejo-runner (default/configuration/lxc/secret). 3. Wire flake (nixosConfigurations + colmena), ipAddresses, ssh. 4. fmt/plan review + commit, no push. Manual: secret-vault keys + Forgejo token.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Config committed locally, not pushed. Terraform plan: 1 add/0 change. Nix eval verified. MANUAL left: keygen + secret-vault re-encrypt, terraform apply, colmena deploy, Forgejo runner token.

Renamed to emori per 100-series convention. Plan: 1 add (emori) + 1 destroy (empty forgejo-runner 104). Eval true.

Builder instance added (ci-builder label, socket mount, capacity 1). Eval verified. Needs redeploy to emori.
<!-- SECTION:NOTES:END -->
