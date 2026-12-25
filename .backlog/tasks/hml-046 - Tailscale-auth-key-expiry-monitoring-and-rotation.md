---
id: HML-046
title: Tailscale auth-key expiry monitoring and rotation
status: In Progress
assignee: []
created_date: '2026-10-20 23:32'
updated_date: '2026-12-25 11:25'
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
- [x] #1 Monitoring detects approaching expiry against configurable threshold without creating keys
- [x] #2 Replacement created only when needed, stored as new secret version and verified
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

2026-12-25: first real end-to-end rotation (Kestra ops.operations/tailscale-key-rotation).
- The stored key (Secret Manager v3, kWskEVAwNK11) had been overwritten by a stale Terraform tfvars value on 2026-12-13 and no longer existed in Tailscale; the job tracked the API token instead and kept reporting 'not required'.
- Fixes (pushed): secretAccessor for node re-auth (2c2304e); track the stored key, treat a missing one as expired, fallback ignores API tokens, 5 new tests, 26 pass (345713e); Terraform ignores secret_data and rotation metadata after creation (e75da3a); retries removed from the flow because a failed retry left executions RUNNING and blocked the schedule (3788c49); secretmanager.admin on tailscale-authkey only, needed for secrets.update, custom role not possible (2084655 tried, f04f52c); rotation state moved from labels to annotations, since label values reject timestamps and mixed-case ids (0659a69); pinned host keys for re-auth targets (ca87041).
- Evidence AC1: execution 2PbxfyA7M50THKYDL7frGT logged source=stored days_left=90.0 threshold=14, rotation not required, no key created.
- Evidence AC2: execution 106HPvvEJsjXCWKzuvPvf0 created kkoxfR3TXA21 (expires 2027-03-25) as a new secret version with annotations; the next run read it back as source=stored. Node re-auth with it brought github-runner back (PLB-011).
- Not yet verified: lock behaviour under concurrency against real GCP, and that the Discord failure alert fires on a failed run (AC3). terraform/envs/prod/terraform.tfvars still holds the dead key; harmless now that secret_data is ignored, but should become a placeholder.
<!-- SECTION:NOTES:END -->
