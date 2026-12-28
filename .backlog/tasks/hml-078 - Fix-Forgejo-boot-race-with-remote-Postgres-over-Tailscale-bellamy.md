---
id: HML-078
title: Fix Forgejo boot race with remote Postgres over Tailscale (bellamy)
status: In Progress
assignee:
  - '@thein3rovert'
created_date: '2026-12-28T16:08:33Z'
labels:
  - forgejo
  - bellamy
  - bug
dependencies: []
ordinal: 99000
workflow_history:
  - at: '2026-12-28T16:08:34Z'
    status: In Progress
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
After the 2026-12-28 bellamy reboot, forgejo.service failed twice and took ~4 min to start: its pre-start migration hung on PING DATABASE until the 90s start timeout. Forgejo's Postgres is remote (host emily/nixos at 100.105.217.77 over Tailscale), but the unit only orders after network.target, so at boot it races tailscaled and the connection hangs instead of failing fast. Latent since the Postgres move; bellamy had not rebooted for 167 days.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 forgejo.service is ordered after and wants tailscaled.service and network-online.target when the database is remote Postgres
- [ ] #2 Forgejo pre-start waits (bounded) for the Postgres TCP port before migrating, failing clearly if it stays unreachable
- [ ] #3 Start timeout covers the wait plus migration
- [ ] #4 Deployed to bellamy; forgejo active and code.thein3rovert.dev responds
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. forgejo module: when database = postgresql, add after/wants tailscaled.service + network-online.target
2. preStart = mkBefore bounded wait for host:port via bash /dev/tcp (180s)
3. serviceConfig.TimeoutStartSec = 5min
4. Build bellamy colmena node and inspect the unit
5. Deploy with devShell colmena, verify forgejo + code.thein3rovert.dev
<!-- SECTION:PLAN:END -->
