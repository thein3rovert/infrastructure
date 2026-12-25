---
id: HML-074
title: Remove duplicate ops/tailscale-key-rotation flow from Kestra
status: Done
assignee:
  - '@opencode'
created_date: '2026-12-25 10:27'
updated_date: '2026-12-25 10:28'
labels:
  - kestra
dependencies: []
priority: medium
type: bug
ordinal: 96000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
SyncFlows maps kestra/production/operations/*.yml to namespace ops.operations, so the Git-managed flow is ops.operations/tailscale-key-rotation. A stale hand-made copy, ops/tailscale-key-rotation (rev 22, last edited 2026-10-28), is still enabled, so two rotations fire every day at 06:00.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 No running execution of ops/tailscale-key-rotation is left behind
- [x] #2 ops/tailscale-key-rotation is deleted; ops.operations/tailscale-key-rotation remains enabled with its 06:00 trigger
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
2026-12-25: The stale manual run bHQRTDUi4F4fWX04uIwlE (working_dir on attempt 3, run_rotation FAILED from the Vault 403) was still RUNNING. DELETE /executions/{id}/kill returns 405 on this Kestra version; DELETE /executions/kill/by-ids worked (202) and the run is KILLED. DELETE /flows/ops/tailscale-key-rotation returned 204; a GET now returns 404. ops.operations/tailscale-key-rotation remains enabled with trigger weekly-monday cron '0 6 * * *'. Not changed (user's choice): the retry on run_rotation still re-runs the whole WorkingDirectory on failure.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Deleted the stale hand-made ops/tailscale-key-rotation flow, after killing its stuck manual run, so only the Git-synced ops.operations/tailscale-key-rotation fires at 06:00. Verified via the Kestra API: old flow 404, run KILLED, synced flow enabled. Kestra-only change, nothing in Git.
<!-- SECTION:FINAL_SUMMARY:END -->
