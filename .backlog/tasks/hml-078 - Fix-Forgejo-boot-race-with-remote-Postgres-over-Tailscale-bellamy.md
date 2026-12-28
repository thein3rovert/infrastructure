---
id: HML-078
title: Fix Forgejo boot race with remote Postgres over Tailscale (bellamy)
status: Done
assignee:
  - '@thein3rovert'
created_date: '2026-12-28T16:08:33Z'
updated_date: '2026-12-28T16:12:46Z'
field_updated_at:
  status: '2026-12-28T16:12:46.681Z'
  content: '2026-12-28T16:12:46.681Z'
labels:
  - forgejo
  - bellamy
  - bug
dependencies: []
modified_files:
  - modules/nixos/services/cicd/forgejo/default.nix
ordinal: 99000
workflow_history:
  - at: '2026-12-28T16:08:34Z'
    status: In Progress
  - at: '2026-12-28T16:12:46Z'
    from: In Progress
    status: Done
    checked: {ac: [1, 2, 3, 4]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
After the 2026-12-28 bellamy reboot, forgejo.service failed twice and took ~4 min to start: its pre-start migration hung on PING DATABASE until the 90s start timeout. Forgejo's Postgres is remote (host emily/nixos at 100.105.217.77 over Tailscale), but the unit only orders after network.target, so at boot it races tailscaled and the connection hangs instead of failing fast. Latent since the Postgres move; bellamy had not rebooted for 167 days.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 forgejo.service is ordered after and wants tailscaled.service and network-online.target when the database is remote Postgres
- [x] #2 Forgejo pre-start waits (bounded) for the Postgres TCP port before migrating, failing clearly if it stays unreachable
- [x] #3 Start timeout covers the wait plus migration
- [x] #4 Deployed to bellamy; forgejo active and code.thein3rovert.dev responds
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. forgejo module: when database = postgresql, add after/wants tailscaled.service + network-online.target
2. preStart = mkBefore bounded wait for host:port via bash /dev/tcp (180s)
3. serviceConfig.TimeoutStartSec = 5min
4. Build bellamy colmena node and inspect the unit
5. Deploy with devShell colmena, verify forgejo + code.thein3rovert.dev
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Live unit on bellamy: Wants/After include tailscaled.service + network-online.target, TimeoutStartUSec=5min. preStart (mkBefore) polls the DB host:port via bash /dev/tcp, 2s connect timeout, 90 tries. Success path exercised on deploy (loop passed immediately). Failure path tested locally with a 3-try copy against 192.0.2.1: clear message, exit 1 after 8s. Deploy via devShell colmena (buildOnTarget) succeeded; forgejo active, code.thein3rovert.dev 303, system running. A normal start still takes ~75s: two Forgejo schema passes against the laptop Postgres at ~40ms RTT (pre-start migrate ~38s, web ~38s), not a hang. systemd re-arms TimeoutStartSec per phase, so worst case is <=180s wait + ~40s migrate in start-pre. Commit 574fb5b.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Forgejo on bellamy uses Postgres on the laptop over Tailscale but was only ordered after network.target, so at boot it raced tailscaled and the migration DB ping hung until the 90s timeout (two failures, ~4 min to start after the 2026-12-28 reboot). For remote Postgres, the forgejo module now orders after and wants tailscaled + network-online.target, waits up to 180s for the DB port before migrating (clear error and exit 1 if unreachable), and raises TimeoutStartSec to 5min. Deployed to bellamy and verified (unit properties, forgejo active, site 303); failure path tested locally. Remaining limitation: Forgejo still cannot start while the laptop (DB host) is off; that is a design choice, not fixed here.
<!-- SECTION:FINAL_SUMMARY:END -->
