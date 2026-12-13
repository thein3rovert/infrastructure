---
id: HML-065
title: 'Manage Vault with Terraform - structure in code, secrets in Vault'
status: Done
assignee: []
created_date: '2026-11-28 23:34'
updated_date: '2026-11-28 23:34'
labels: []
dependencies: []
priority: medium
ordinal: 87000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Vault held all homelab secrets but nothing around them was managed: no policies in code, no proper logins, root token pasted in tfvars and used for UI. Establish the split where Terraform owns structure (mounts, policies, auth) and Vault owns all secret values.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Existing mount and policies tracked in Terraform with clean plans
- [x] #2 Terraform authenticates via short-lived AppRole credentials with no static token on disk
- [x] #3 Daily UI login works without the root token
- [x] #4 Vault module README and homelab skill document the workflow
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. Import existing mount and policies into terraform/modules/vault
2. Add missing least-privilege policies (cloudflare, uptime) and apply
3. Enable AppRole with dev/prod/admin roles, switch provider to AppRole login
4. Set up userpass for daily UI, retire GitHub auth attempt
5. Harden devShell hook, write module README and skill reference
6. Update Obsidian vault doc and write blog post
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Imported secret/ mount, rotation-reader/writer policies, userpass backend into state; added proxmox-read, cloudflare-read, uptime-read, admin policies. Plans clean (0 add/0 change/0 destroy) before each apply.

Enabled approle backend with terraform-dev, terraform-prod, terraform-vault-admin roles (1h TTL). Provider switched to auth_login; vault_token removed from tfvars. Per-run flow: export TF_VAR_approle_secret_id from fresh SecretID.

GitHub auth detour: org config held the username as org (no such org exists), login failed org check. Replaced with userpass/thein3rovert mapped to admin; user confirmed UI login works. Hit provider v4.8.0 vault_github_user nil panic, used vault_generic_endpoint instead; vault_github_auth_backend takes path not backend.

devShell hook now guards vault calls behind token lookup. Wrote terraform/modules/vault/README.md, sk-homelab vault-management.md reference, updated Obsidian vault doc with command log, wrote blog draft in user style across all three vault copies.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Vault structure now managed in terraform/modules/vault (mount, 6 policies, AppRole + userpass auth) with all pre-existing resources imported. Terraform logs in via short-lived AppRole SecretIDs, daily UI via userpass/thein3rovert, root token retired to password manager. Verified with clean 0/0/0 plans, successful applies, and confirmed UI login. Documented in module README, sk-homelab reference, Obsidian vault doc, and a blog draft.
<!-- SECTION:FINAL_SUMMARY:END -->
