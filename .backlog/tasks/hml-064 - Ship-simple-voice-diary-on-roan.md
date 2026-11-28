---
id: HML-064
title: Ship simple-voice-diary on roan
status: In Progress
assignee:
  - '@thein3rovert'
created_date: '2026-11-28 20:56'
updated_date: '2026-11-28 20:58'
labels: []
dependencies: []
references:
  - 'https://github.com/MarecekW/simple-voice-diary'
ordinal: 86000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Self-host MarecekW/simple-voice-diary (private voice journal, single Docker image ghcr.io/marecekw/simple-voice-diary, port 8080, /data on local disk) on roan LXC via NixOS oci-containers module + tailnet routing, so it is reachable over HTTPS with large/slow uploads working and first admin account created.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 NixOS module builds: voice-diary container runs on roan via colmena with /var/lib/voice-diary:/data persisted
- [ ] #2 Reachable over HTTPS with TRUST_PROXY set and 200MB / long-timeout uploads working; /healthz returns ok
- [ ] #3 First admin account created; backups cover /data
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. Add containerPorts.voice-diary=8095 in modules/base/networks/default.nix. 2. Add localNetworkMap.voice-diary (roan, vHost voice-diary.l.thein3rovert.com). 3. Add ipRegistry.voice-diary on roan tailscaleIp. 4. New module modules/nixos/services/web/voice-diary/default.nix (oci-containers ghcr.io/marecekw/simple-voice-diary, TRUST_PROXY=1, /var/lib/voice-diary:/data, firewall). 5. Wire web/default.nix import + traefikk service/router + grafana blackbox target + enable on roan. 6. Verify with nix flake check / colmena dry + commit per phase.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Implemented, not yet deployed. Commits 60bc7a0 (network wiring: port 8095, vHost voice-diary.l.thein3rovert.com, backend 100.99.235.113:8095) and e93a838 (module + traefik router/service + 1h readTimeout + blackbox target + roan enable). nix eval verified on roan and nixos configs. Remaining: colmena apply --on roan, then colmena apply --on nixos (Traefik lives on desktop - warn before rebuild, restarts live services), then curl :8095/healthz, create first admin account immediately, verify https route + probe.
<!-- SECTION:NOTES:END -->
