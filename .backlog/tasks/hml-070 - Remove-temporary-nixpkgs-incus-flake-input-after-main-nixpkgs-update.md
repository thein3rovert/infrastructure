---
id: HML-070
title: Remove temporary nixpkgs-incus flake input after main nixpkgs update
status: To Do
assignee: []
created_date: '2026-12-13 20:36'
updated_date: '2026-12-13 20:36'
labels:
  - nixos
  - incus
dependencies:
  - HML-059
priority: low
ordinal: 92000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Host `nixos` runs Incus from a dedicated flake input `nixpkgs-incus` (nixos-unstable, locked 2026-12-09, Incus 7.7.0) so Incus could move to the feature line without updating the whole system. Once the main `nixpkgs` pin is updated, the extra input is redundant and should be removed so Incus follows the main pin again. Note: Incus DB upgrades are one-way, so the main pin's `pkgs.incus` must be >= the version currently running.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 flake.nix no longer declares the nixpkgs-incus input and flake.lock has no nixpkgs-incus node
- [ ] #2 modules/nixos/programs/incus/default.nix sets virtualisation.incus.package = pkgs.incus (feature line, not incus-lts)
- [ ] #3 The evaluated Incus version on host nixos is equal to or newer than the version currently running (no downgrade)
- [ ] #4 Host nixos builds successfully and incus list works after switch
<!-- AC:END -->
