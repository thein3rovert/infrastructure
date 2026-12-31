---
id: HML-081
title: 'OpenShell sandbox agent workflow: implement phases 1-8'
status: To Do
assignee: []
created_date: '2026-12-31T01:16:23Z'
updated_date: '2026-12-31T02:17:16Z'
field_updated_at:
  content: '2026-12-31T02:17:16.237Z'
labels:
  - openshell
  - agent
  - infra
dependencies: []
type: enhancement
ordinal: 102000
workflow_history:
  - at: '2026-12-31T01:16:24Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Goal: run agent tasks in disposable OpenShell sandboxes instead of the OpenCode harness on nixos. State lives outside the sandbox. Agents read infrastructure and propose changes; they never apply them.
Flow: Hermes/manual/cron -> GitHub Actions -> agent runner (jasper) -> OpenShell sandbox (nixos Incus VM) -> clone config + vault -> investigate read-only -> PR to IaC repo + note out -> owner review/merge -> apply runner (Ansible/Terraform).
Rules: check current OpenShell/GitHub/Tailscale docs before writing commands or policy (never guess syntax); ask owner before changing Tailscale ACLs, SSH users, Vault or branch protection, keeping an existing access path open; no secrets in git/images/logs; finish and verify each phase before the next.
Decisions 2026-12-31: sandbox host stays the existing Incus VM on nixos, bumped to 4 CPU / 8 GiB; agent runner = new Terraform LXC "jasper" VMID 108 on mount-weather (2c/2G/20G Ubuntu); thein3rovert/infrastructure repo is PUBLIC (free plan branch protection/rulesets available, no Pro needed); Obsidian vault is Obsidian-Sync backed (ob-sync, not git) so per-task notes must land via a git notes path, not the brain vault directly; Vault on becca looked inactive 2026-12-31 (verify before Phase 3). Existing Ubuntu GitHub Actions runner (VMID 120) and nightblood sbx setup are left alone.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 All 8 phase tasks Done with verification evidence
- [ ] #2 Agent path proven end-to-end: trigger -> sandbox -> PR -> owner merge -> apply
- [ ] #3 Old OpenCode harness SSH keys removed only after trial (Phase 8)
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
REV2 2026-12-31 (owner plan): NO separate notes repo. Notes live only in Obsidian vault on trikru (always-on copy, rrsync-confined, sandbox host key never in sandbox). trikru owns Agent-Notes/ (PC pulls --ignore-existing); PC owns Homelab/ and pushes to trikru; sandbox host rsyncs Homelab/ in and the new note out, host-side only. Folders created on trikru; rrsync + LAN path verified; tag:agent + Tailscale-join still owner-approved (Phase 2). run-agent.sh rev2 + policy updated (commit 843e64a, pushed).
<!-- SECTION:NOTES:END -->
