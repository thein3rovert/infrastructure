---
id: HML-059
title: Nixpkgs update Jul-Nov 2026
status: To Do
assignee: []
created_date: '2026-11-13 21:39'
labels: []
dependencies: []
ordinal: 77000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Bump nixpkgs e7a3ca (Jul 11) to d4f25a3 (Nov 11) on update branch. Do NOT land on main directly. Rebuild all hosts, fix dependency breakage as subtasks. Context: herdr work on main reverted nixpkgs to Jul, herdr comes from own flake (0.9.5) so update is independent.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 nix flake update nixpkgs on update branch
- [ ] #2 nixos-rebuild succeeds for nixos host
- [ ] #3 breakage tracked as subtasks
<!-- AC:END -->
