---
id: HML-046
title: Tailscale auth-key expiry monitoring and rotation
status: In Progress
assignee: []
created_date: '2026-10-20 23:32'
updated_date: '2026-10-28 14:05'
labels: []
dependencies: []
ordinal: 61000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Scheduled job to monitor Tailscale auth-key expiry and rotate into GCP Secret Manager with safe defaults: no auto-revoke initially, dry-run first, least-privilege SA, auditable logs without secrets.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Monitoring detects approaching expiry against configurable threshold without creating keys
- [ ] #2 Replacement created only when needed, stored as new secret version and verified
- [ ] #3 No duplicate rotations under retries/concurrency; failures alert loudly
- [ ] #4 No secrets in repo, state exposure documented, tests cover failure modes
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. Inspect terraform + repo conventions 2. Build rotation job (Python, Cloud Run Job + Scheduler via Terraform, dry-run default) 3. Unit tests with mocked APIs 4. Local tests + fmt/validate 5. Staged rollout docs, no apply/revoke without approval
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Removed stale duplicate ops.operations/tailscale-key-rotation (rev4, same schedule = double-run hazard). Live flow remains ops/tailscale-key-rotation. If sync recreates it, sync dir-mapping needs review.
<!-- SECTION:NOTES:END -->
