---
id: HML-073
title: 'Kestra: replace static Vault token with AppRole login per run'
status: Done
assignee:
  - '@opencode'
created_date: '2026-12-25 10:27'
updated_date: '2026-12-25 10:44'
labels:
  - kestra
  - vault
  - bug
dependencies: []
priority: high
type: bug
ordinal: 95000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Kestra's kv('VAULT_TOKEN') in namespace ops was set on 2026-10-25 and expired around 2026-11-26 (32-day default max TTL). Vault now returns 403 on every path. Flows don't notice: curl -sf | jq writes an empty file, which surfaced as 'Invalid vault password' in ops/tailscale-key-rotation. The same token is used by the postgres, homelab and nfs backups, the k3s flows and the test flows (8 production flows). Replace the static token with an AppRole that Kestra logs in to at the start of every task, so nothing long-lived can expire.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Terraform vault module: kestra-reader policy (read secret/data/ansible, ssh, gcp/*, s3) and a kestra AppRole (short token TTL, non-expiring secret_id bound to marcus) applied
- [x] #2 VAULT_ROLE_ID and VAULT_SECRET_ID stored in Kestra KV namespace ops; values never printed or committed
- [x] #3 AppRole login from a task container on marcus returns a token that can read all four secret paths
- [x] #4 Every production flow that used kv('VAULT_TOKEN') logs in via AppRole instead
- [x] #5 After push and sync: a Vault-using flow (test-key-vault-connection or postgres-backup) succeeds end to end
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. Terraform (terraform/envs/vault): add vault_policy kestra_reader + vault_approle_auth_backend_role kestra (token_ttl 1h, max 1h, secret_id_ttl 0, secret_id/token bound to marcus 100.94.20.21/32). Plan, apply.
2. Generate a secret_id with the admin CLI; write role_id/secret_id to Kestra KV (ops) through the API without printing.
3. Smoke-test the login from a container on marcus.
4. Flows: replace env VAULT_TOKEN with VAULT_ROLE_ID/VAULT_SECRET_ID and add an AppRole login line that exports VAULT_TOKEN before the existing curls.
5. Commit per phase; ask before pushing (Kestra syncs from GitHub main hourly); verify with a run; remove the dead VAULT_TOKEN KV.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Terraform (envs/vault), targeted at module.vault.vault_policy.kestra_reader and vault_approle_auth_backend_role.kestra: plan 2 to add, 0 change; applied. userpass_password was a placeholder; targeting kept user_thein3rovert out of the plan.
KV: VAULT_ROLE_ID / VAULT_SECRET_ID written to Kestra KV ops through PUT /namespaces/ops/kv/{key}. This version needs Content-Type text/plain with a JSON-quoted body (application/json gives 415). The first attempt stored the nix devShell welcome banner as the role id; fixed by passing labelled ROLE=/SECRET= lines. Orphan SecretIDs destroyed; the role has exactly 1.
Smoke test from a kestra/kestra container on marcus: login OK; secret/ansible, ssh, gcp/service-account, s3 all 200; secret/proxmox 403; revoke-self 204. The same real credentials from the nixos desktop are refused: 'source address 100.105.217.77 unauthorized by CIDR restrictions'.

Flows: a one-off script converted 17 tasks in 8 production flows (env VAULT_TOKEN -> VAULT_ROLE_ID/VAULT_SECRET_ID, plus an AppRole login after the jq install line in beforeCommands, so it runs before any Vault curl). Removed the unused vault_token vars from the k3s flows. test-key-vault-connection now calls Vault directly at 100.92.136.66:8200; going through vault.l.thein3rovert.com means Traefik on the desktop, whose IP the bound token rejects. All 8 pass Kestra's /flows/validate.
Found while testing: Kestra tasks run on the worker VM indra (100.83.211.40), not marcus. The first in-Kestra login was refused by the CIDR binding ('source address 100.83.211.40 unauthorized'). Added indra to both bindings (commit 510fdd7; plan 1 change). KV inheritance from ops into child namespaces works (role/secret id len 36 inside an ops.test task).
Smoke test (temporary flow ops.test/approle-smoke, deleted afterwards): SUCCESS; secret/ansible, ssh, gcp/service-account, s3 all 200; revoke-self 204.
Gotchas for flow authors: Pebble treats '{#' as a comment start, so ${#VAR} breaks rendering; plain YAML list items containing ': ' parse as maps, so use >- blocks.
Commits 98dc70b, 510fdd7, 7de6e52; pushed to origin/main (user-approved, 24 commits). Triggered sync_from_git (SUCCESS); synced flows have AppRole refs and 0 static-token refs. Not run: test-vault-s3-connection, because it prints the full S3 secret to logs (echo $VAULT_RESPONSE | jq). Running postgres-backup and a live tailscale-key-rotation (user-approved) for end-to-end proof.

End to end (user-approved runs, 2026-12-25):
- ops.backup/postgres-backup 4yDzaMkG7lkVrahH6V86bj: SUCCESS; all 5 AppRole-using tasks (setup_ssh_key, setup_vault_pass, setup_gcp_creds, run_ansible, verify_backup_in_gcs) succeeded on attempt 1.
- ops.operations/tailscale-key-rotation 2tYzgAimzMFqUIOGnrvSQt (live): SUCCESS, 1 attempt per task. rotation not required (key kaJKQey3q721CNTRL, 29.1 days left, threshold 14); re-auth skipped; PLAY RECAP failed=0 on indra, lincoln, octavia, raven, srv-prod-01, localhost.
Removed the dead VAULT_TOKEN from Kestra KV ops (200) after confirming no flow in Kestra references it. kestra/tests/test-vault-s3-connection.yml (not synced) still has the old pattern.
Found during verification (separate task): postgres-backup is a silent no-op. Every postgres-gcs-backup role task is skipped and the newest GCS objects are from 2026-09-10.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Kestra's static VAULT_TOKEN had expired (~2026-11-26), so every Vault-reading flow got 403s that surfaced as misleading errors ('Invalid vault password'). Replaced it with a Terraform-managed kestra AppRole (read-only kestra-reader policy; 1h tokens; non-expiring SecretID bound to marcus + the worker indra). 17 tasks in 8 flows now log in per task and fail loudly if the login fails. Verified: smoke flow read all 4 secret paths (200; proxmox 403); credentials refused from the desktop; postgres-backup and a live tailscale-key-rotation both SUCCESS after push and sync. Dead token removed from KV. Commits 98dc70b, 510fdd7, 7de6e52 (pushed).
<!-- SECTION:FINAL_SUMMARY:END -->
