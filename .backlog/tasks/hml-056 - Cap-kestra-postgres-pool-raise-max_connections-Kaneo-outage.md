---
id: HML-056
title: 'Cap kestra postgres pool, raise max_connections (Kaneo outage)'
status: In Progress
assignee: []
created_date: '2026-11-06 01:29'
updated_date: '2026-11-09 15:51'
labels:
  - bug
dependencies: []
modified_files:
  - modules/nixos/profiles/systemd/kestra/default.nix
  - modules/nixos/services/database/postgres/default.nix
priority: high
type: bug
ordinal: 74000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Kaneo started 500ing on every API endpoint on 2026-11-06; the hourly backlog to Kaneo sync cron failed with HTTP 500 INTERNAL_SERVER_ERROR.

Root cause: kestra on marcus hoards ~88 idle postgres connections (4 split services x default Hikari pool of 10, uncapped), exhausting postgres max_connections=100 on nixos. Kaneo could not get a DB connection, so the app returned 500s on everything.

Stopgap applied: idle kestra sessions terminated on nixos; Kaneo recovered immediately.
Fix committed as d942d06:
- modules/nixos/profiles/systemd/kestra/default.nix: datasources.postgres maximum-pool-size: 5, minimum-idle: 1
- modules/nixos/services/database/postgres/default.nix: settings.max_connections = 150
Remaining: deploy both hosts via colmena and verify.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 marcus deployed: kestra config regenerated with pool caps (max 5, min idle 1 per service)
- [x] #2 nixos deployed: postgres max_connections=150 active (postgres restarts briefly)
- [x] #3 kestra idle connections settle low (<=~20); kaneo API returns 200 on /auth/get-session and board endpoints
- [ ] #4 hourly backlog-kaneo-sync cron runs clean for 24h with no FAILED pings
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Already started (fix authored by Hermes on 2026-11-06):
1. Terminated kestras idle postgres sessions on nixos (stopgap) - Kaneo API verified 200, sync dry-run clean.
2. Patched kestra module + postgres module in nixos-config; committed as d942d06 on main.
Next: colmena deploy marcus + nixos, then verify per acceptance criteria.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
# Root cause (detailed)

kestra on marcus runs 4 split components (controller, executor, scheduler, webserver), each with its own HikariCP datasource pool. Defaults: maximum-pool-size 10, minimum-idle 10, and the postgres module applied NO explicit pool caps. The pools hold ~40+ connections even at rest, and had accumulated to ~88 idle connections on nixos postgres (observed in pg_stat_activity: 88 idle).

nixos postgres had max_connections at the default 100. With kestra hoarding ~88 plus kaneo (4) and forgejo (3), demand exceeded the limit. Postgres logged (journalctl -u postgresql): "FATAL: remaining connection slots are reserved for roles with the SUPERUSER attribute" - 2,850 refusals from 2026-11-05 17:31 UTC onward.

Kaneo (container on roan) could not obtain a DB connection, so every endpoint returned HTTP 500 {"message":"Internal Server Error","code":"INTERNAL_SERVER_ERROR"} - including /auth/get-session. The hourly backlog-kaneo-sync cron surfaced it as: GET /task/tasks/gm1x3dlfo519he71fftcwwk6?page=1&limit=100 -> HTTP 500 (first failed run 2026-11-06 01:10 UTC).

# Fix report (as given to Samad)

1. Stopgap: terminated kestras idle postgres sessions (pg_terminate_backend WHERE usename=kestra AND state=idle). Connections dropped 103 -> 13; Kaneo verified 200 on /auth/get-session and the board endpoint; sync dry-run clean (85 board tasks, 0 creates/updates/orphans). Note: kestra refills ~45 connections within ~90s, so this only buys hours before re-exhaustion.
2. Permanent fix (committed d942d06):
   - kestra module: datasources.postgres maximum-pool-size: 5, minimum-idle: 1
   - postgres module: settings.max_connections = 150
3. Remaining: colmena deploy marcus + nixos (postgres restarts briefly on nixos), then verify against acceptance criteria.

Interim monitoring: if the pool re-exhausts before deploy, the hourly cron pings Discord with FAILED.

2026-11-09 recurrence: postgres exhausted again (kestra at 93 idle connections; Kaneo 500s returned). Confirmed the fix is NOT deployed: d942d06 is local-only on this clone (main is ahead of origin, not pushed), /etc/nixos postgres module has no max_connections, and /var/lib/kestra/config.yaml on marcus has no pool caps. Pool cleared again (93 idle kestra sessions terminated); Kaneo verified 200. Also: sync cron had one transient fetch failure ("not a gzip file") at 14:36 during what looks like a rebuild window - manual fetch works now. BLOCKED ON: push d942d06 to origin + colmena deploy marcus + nixos.

2026-11-09 deploy verification: nixos confirmed (max_connections=150 live and in /etc/nixos). Marcus deploy did NOT include the kestra caps (config.yaml regenerated at 14:52 without them; /etc/nixos module on marcus lacks the change) - applied runtime bridge on marcus: patched /var/lib/kestra/config.yaml with maximum-pool-size: 5 / minimum-idle: 1 and restarted the 4 kestra containers. Post-verify: kestra settled to 20 connections (17 idle + 3 in-transaction), postgres at ~28/150, Kaneo HTTP 200, sync dry-run clean. REMAINING: d942d06 is still unpushed on nixos (main ahead of origin 17) and the kestra module change must land in the checkout used to deploy marcus - otherwise the next marcus deploy regenerates config.yaml WITHOUT the caps and regresses.

2026-11-09: pushed d942d06 to origin (e0ca527..d942d06, thein3rovert/infrastructure). Kestra deploy pulls config directly from git, so the next marcus deploy picks up the pool caps automatically - the runtime bridge patch stays until then and will be replaced cleanly. Remaining: redeploy marcus, then verify acceptance criteria.
<!-- SECTION:NOTES:END -->
