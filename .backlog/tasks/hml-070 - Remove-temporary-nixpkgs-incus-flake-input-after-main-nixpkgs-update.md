---
id: HML-070
title: Remove temporary nixpkgs-incus flake input after main nixpkgs update
status: Done
assignee:
  - '@thein3rovert'
created_date: '2026-12-13T20:36:00Z'
updated_date: '2026-12-28T16:16:12Z'
field_updated_at:
  status: '2026-12-28T16:16:12.186Z'
  assignee: '2026-12-28T15:22:00.635Z'
  content: '2026-12-28T16:16:12.186Z'
labels:
  - nixos
  - incus
dependencies:
  - HML-059
modified_files:
  - flake.nix
  - flake.lock
  - modules/nixos/programs/incus/default.nix
priority: low
ordinal: 92000
workflow_history:
  - at: '2026-12-28T15:22:00Z'
    from: To Do
    status: In Progress
  - at: '2026-12-28T15:24:02Z'
    checked: {ac: [1, 2, 3]}
  - at: '2026-12-28T16:16:12Z'
    from: In Progress
    status: Done
    checked: {ac: [4]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Host `nixos` runs Incus from a dedicated flake input `nixpkgs-incus` (nixos-unstable, locked 2026-12-09, Incus 7.7.0) so Incus could move to the feature line without updating the whole system. Once the main `nixpkgs` pin is updated, the extra input is redundant and should be removed so Incus follows the main pin again. Note: Incus DB upgrades are one-way, so the main pin's `pkgs.incus` must be >= the version currently running.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 flake.nix no longer declares the nixpkgs-incus input and flake.lock has no nixpkgs-incus node
- [x] #2 modules/nixos/programs/incus/default.nix sets virtualisation.incus.package = pkgs.incus (feature line, not incus-lts)
- [x] #3 The evaluated Incus version on host nixos is equal to or newer than the version currently running (no downgrade)
- [x] #4 Host nixos builds successfully and incus list works after switch
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. Record running Incus version on nixos (7.8.0 expected)
2. Remove nixpkgs-incus input from flake.nix and the incusPkgs binding; set virtualisation.incus.package = pkgs.incus
3. nix flake lock to drop the nixpkgs-incus node
4. Verify evaluated pkgs.incus >= running version (no DB downgrade) and nixos builds
5. User switches; verify incus list
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Removed nixpkgs-incus input + incusPkgs binding; package = pkgs.incus. nix flake lock removed only the nixpkgs-incus node (0 other input changes). Configured incus = /nix/store/43yay8s3...-incus-7.8.0, identical to the previous nixpkgs-incus path; running client/server 7.8 -> no downgrade. nixos, bellamy, roan eval OK; nixos toplevel built. Commit 826e69b. Pending: user switch + incus list (AC #4).

User switched nixos to nixos-system-nixos-27.05.20261224.cdaea04 (16:15). Verified: incus + incus.socket active, ExecStart uses incus-7.8.0, client/server 7.8, incus list works (openshell VM stopped, last used 2026-12-13, no autostart, so unaffected), no failed units.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Removed the temporary nixpkgs-incus flake input now that the main nixpkgs pin ships the same Incus. virtualisation.incus.package follows pkgs.incus again; nix flake lock dropped only that node. The Incus store path is identical (incus-7.8.0), so no database downgrade. Built, switched on nixos and verified incus list. Commit 826e69b.
<!-- SECTION:FINAL_SUMMARY:END -->
