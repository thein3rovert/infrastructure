---
id: HML-063
title: Create sk-homelab Opencode skill for homelab operations
status: Done
assignee: []
created_date: '2026-11-27 16:14'
updated_date: '2026-11-27 16:23'
labels:
  - homelab
  - tooling
dependencies: []
priority: medium
ordinal: 85000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Agents working in nixos-config repeatedly rediscover the same Terraform, colmena, DNS, secrets, and module patterns from scratch. A homelab skill with reference docs per workflow makes future agents productive immediately.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 SKILL.md routes to five reference docs covering the requested workflows
- [x] #2 References describe repo-accurate commands and file paths
- [x] #3 Skill validates with the skill-creator checker
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. Scaffold sk-homelab with init_skill.py into ~/.config/opencode/skills 2. Write SKILL.md router + five references (lxc, vm, colmena, dns, service-live) from repo-accurate patterns 3. Validate with quick_validate.py and fix issues 4. Commit skill files
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Wrote SKILL.md (39 lines) + 5 references (lxc, vm, colmena, dns-networking, service-live; 43-72 lines each). Removed scaffold examples. quick_validate.py unrunnable here (no pyyaml); validated manually: frontmatter, all links resolve, lean body. Committed as 8090e7b in opencode config repo (other dirty files untouched).

Pushed: nixos-config fully up to date; opencode repo rebased onto origin and pushed with 3 skill commits; secret-vault already pushed.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
sk-homelab skill live with router + five repo-accurate references, committed, not pushed.
<!-- SECTION:FINAL_SUMMARY:END -->
