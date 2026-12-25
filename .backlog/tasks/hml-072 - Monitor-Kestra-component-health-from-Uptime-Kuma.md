---
id: HML-072
title: Monitor Kestra component health from Uptime Kuma
status: Done
assignee:
  - '@opencode'
created_date: '2026-12-25 09:36'
updated_date: '2026-12-25 09:47'
labels:
  - monitoring
  - kestra
dependencies:
  - HML-012
priority: medium
type: task
ordinal: 94000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Uptime Kuma (bellamy) had no Kestra monitor, so a 46-day scheduler outage went unnoticed (HML-071). Add HTTP monitors in terraform/envs/prod/uptimekuma.tf for each component's /health endpoint on marcus over Tailscale: webserver 8081, controller 8091, executor 8092, scheduler 8093. /health returns 200 when UP and 503 when DOWN, and refuses connections when the JVM is hung.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Four http monitors for kestra webserver/controller/executor/scheduler exist in uptimekuma.tf with notification_ids = [1]
- [x] #2 terraform plan shows only the four monitor additions; apply succeeds
- [x] #3 All four monitors report UP in Uptime Kuma
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. Add four http monitors (webserver 8081, controller 8091, executor 8092, scheduler 8093 on marcus 100.94.20.21) to terraform/envs/prod/uptimekuma.tf with notification_ids [1].
2. Plan targeted at module.uptimekuma; apply.
3. Verify heartbeats in Kuma.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Reachability from the uptime-kuma container on bellamy: all four ports return 200 over Tailscale. The prod state was locked since 2026-12-13 15:33 UTC by a stale apply from thein3rovert@nixos (lock 1797175994819212, no terraform process running); force-unlocked with user approval. Plan (-target=module.uptimekuma): 4 to add, 0 to change, 0 to destroy. Apply: 4 added. Kuma kuma.db (read-only sqlite query): kestra-webserver/controller/executor/scheduler latest heartbeat status 1 '200 - Ok' at 2026-12-25 09:46:44, 0 down beats.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Uptime Kuma now watches each Kestra component's /health on marcus (8081/8091/8092/8093) with 3 retries and notification_ids [1]. Applied via Terraform after clearing a stale 13 Dec state lock. All four monitors report UP. Commit 5a24de0.
<!-- SECTION:FINAL_SUMMARY:END -->
