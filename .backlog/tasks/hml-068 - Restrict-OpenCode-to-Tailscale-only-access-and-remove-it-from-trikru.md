---
id: HML-068
title: Restrict OpenCode to Tailscale-only access and remove it from trikru
status: Done
assignee: []
created_date: '2026-12-13 01:58'
updated_date: '2026-12-13 01:58'
labels: []
dependencies: []
modified_files:
  - hosts/nixos/configuration.nix
  - homes/thein3rovert/trikru.nix
ordinal: 90000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Records completed hardening of the homelab OpenCode web service (commits 07a0c1b and 5c61f3e).

1. Tailscale-only bind on nixos: the opencode-web service in hosts/nixos/configuration.nix was changed from 0.0.0.0 to config.homelab.ipAddresses.nixos.tailscaleIp (100.105.217.77:4097), so OpenCode is reachable only over the Tailnet. Accepted trade-off: LifeOS dev compose (host.containers.internal:4097) and localhost access break, while LifeOS prod on the dedicated :4098 service is unaffected.

2. Remove OpenCode from trikru: homeSetup.programs.opencode and homeSetup.systemd.opencode-web were disabled in homes/thein3rovert/trikru.nix and deployed via deploy-trikru/deploy-rs. trikru no longer runs a local opencode binary or a :3000 web service; it talks to the nixos server over Tailscale instead.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 opencode-web on nixos listens only on 100.105.217.77:4097 (Tailscale), not 0.0.0.0
- [x] #2 Loopback (127.0.0.1:4097) and LAN access are refused
- [x] #3 LifeOS prod on :4098 remains reachable and unaffected
- [x] #4 trikru no longer runs a local opencode binary or the :3000 opencode-web service
- [x] #5 Deployment verified: nixos-rebuild switch on nixos and deploy-trikru/deploy-rs on trikru completed
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Commit 07a0c1b: opencode-web hostname switched from 0.0.0.0 to config.homelab.ipAddresses.nixos.tailscaleIp (100.105.217.77) in hosts/nixos/configuration.nix. Accepted trade-off that LifeOS dev compose (host.containers.internal:4097) and localhost access break while LifeOS prod :4098 is unaffected.

Commit 5c61f3e: disabled homeSetup.programs.opencode and homeSetup.systemd.opencode-web in homes/thein3rovert/trikru.nix, deployed via deploy-trikru/deploy-rs. trikru now talks to the nixos server over Tailscale.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
OpenCode web is now Tailscale-only (100.105.217.77:4097) on nixos, and trikru no longer runs a local opencode binary or :3000 web service. Verified by user with nixos-rebuild switch and deploy-trikru; bind confirmed listening on 100.105.217.77 only, with LAN/loopback refused.
<!-- SECTION:FINAL_SUMMARY:END -->
