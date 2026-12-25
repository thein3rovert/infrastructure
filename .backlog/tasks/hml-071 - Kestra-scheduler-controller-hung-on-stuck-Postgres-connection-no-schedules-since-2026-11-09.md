---
id: HML-071
title: >-
  Kestra scheduler/controller hung on stuck Postgres connection; no schedules
  since 2026-11-09
status: Done
assignee:
  - '@opencode'
created_date: '2026-12-25 09:22'
updated_date: '2026-12-25 09:32'
labels:
  - bug
  - kestra
dependencies: []
priority: high
type: bug
ordinal: 93000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Kestra UI on marcus stayed up but no scheduled flow (incl. ops.backup postgres/homelab/nfs backups) ran after 2026-11-09 20:03 UTC. Thread dumps: a HikariPool connection-adder thread hung in postgres doAuthentication with no timeout, so the pool (max 5, HML-056) could never refill; controller logs 'Failed to obtain JDBC Connection' every 30s. The scheduler's queue subscriber ended and triggered graceful shutdown, which hangs forever on a socket read with no timeout - JVM never exits, so podman shows Up and systemd Restart=always never fires. Fix: JDBC timeouts so stuck sockets fail, recoverMissedSchedules NONE so a restart does not replay ~46 days of missed runs, restart kestra.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 JDBC URL in the kestra config sets connectTimeout, loginTimeout, socketTimeout and tcpKeepAlive
- [x] #2 Global Schedule plugin default recoverMissedSchedules: NONE is in the kestra config
- [x] #3 marcus deployed; all four kestra containers restarted with the new config
- [x] #4 Triggers advance (sync_from_git nextEvaluationDate moves forward) and no missed-schedule replay flood occurs
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. Edit modules/nixos/profiles/systemd/kestra/default.nix: add JDBC timeout params and plugins.configurations Schedule recoverMissedSchedules NONE.
2. Build marcus and diff against the live system to confirm only kestra changes.
3. colmena apply --on marcus; restart the 4 kestra units so setup-kestra-config regenerates config.yaml.
4. Verify health endpoints, trigger state advances, executions list, and no replay flood.
5. Follow-up (separate): container health checks with --health-on-failure=kill for non-webserver components once their /health endpoints are confirmed.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Evidence 2026-12-25: all trigger updatedAt frozen at 2026-11-09 ~20:03 UTC (incl. hourly sync_from_git). Scheduler thread dump: queue-postgres_0 in AbstractSubscriber.markEnd -> KestraContext shutdown -> GracefulEmbeddedServiceShutdownListener join (hung); service-liveness-manager-task stuck in PgStatement read with no socket timeout; HikariPool connection-adder stuck in ConnectionFactoryImpl.doAuthentication for ~30 days. Scheduler and controller /health on 8081 not listening (executor returns UP). Controller logs 'Failed to obtain JDBC Connection' every 30s. Postgres 100.105.217.77:5432 reachable from marcus. Separate: ops.backup/backup-to-nfs trigger state frozen since 2026-10-25 (predates this outage), so check it after the restart. Edited modules/nixos/profiles/systemd/kestra/default.nix (JDBC timeouts + recoverMissedSchedules NONE). colmena build of marcus: system-level diff is only setup-kestra-config + home-manager theme packages; user approved the full colmena deploy.

Scope change (user request): marcus is headless and must not get the theme work. Added homeSetup.thein3rovert.theme.enable (default off, palette still always set because starship/gtk/dunst read it), enabled it on the nixos desktop only, and moved herdr from the shared base into trikru.nix. Rebuilt the marcus closure: diff vs live is only setup-kestra-config + home-manager zshrc (upstream HISTFILE tweak). Eval: nixos still has theme-switch/matugen/libnotify/herdr; trikru herdr=true, theme=false.
Deployed 2026-12-25: colmena apply --on marcus succeeded; restarted the 4 kestra units; /var/lib/kestra/config.yaml now has the JDBC timeouts and recoverMissedSchedules: NONE; all 4 containers Up.
Commits: bc14e91 fix(kestra) postgres timeouts + recoverMissedSchedules NONE; 9a9ca50 refactor(home) theme/herdr off headless hosts.

Verification 2026-12-25 ~09:32 UTC (90s after restart): /health on 8081 returns 200 for scheduler, executor, controller and webserver. 0 ERROR lines in scheduler/controller logs over 3 min. Every enabled trigger updated at 09:31 with a future nextEvaluationDate (sync_from_git 09:59, postgres-backup 12-26 03:15, homelab-services-backup 12-27 09:00, tailscale-key-rotation x2 12-26 06:00). backup-to-nfs, frozen since 10-25, also recovered (next 23:00 today). executions/search total=0, so no missed-schedule replay. Follow-up idea, not in scope: a podman health check with --health-on-failure=kill on scheduler/executor/controller would catch a hung JVM (all now serve /health on 8081).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Kestra on marcus stopped running scheduled flows on 2026-11-09. A hung Postgres login (no JDBC timeouts) blocked the Hikari pool and left the scheduler stuck in graceful shutdown while podman/systemd still reported it up. Added connectTimeout/loginTimeout/socketTimeout/tcpKeepAlive to the JDBC URL and a global recoverMissedSchedules: NONE (bc14e91). Kept the theme tooling and herdr off headless hosts so the marcus deploy only shipped the Kestra change (9a9ca50). Deployed with colmena and restarted the 4 containers. Verified: all /health 200, triggers advancing to future dates, no replay executions, no errors.
<!-- SECTION:FINAL_SUMMARY:END -->
