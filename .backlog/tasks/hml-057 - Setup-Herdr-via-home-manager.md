---
id: HML-057
title: Setup Herdr via home-manager
status: Done
assignee: []
created_date: '2026-11-13 20:35'
updated_date: '2026-11-13 20:35'
labels: []
dependencies: []
ordinal: 75000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Add programs.herdr with mutableSettings and onboarding=false following hoenn aly pattern, adapted to homeSetup pattern. Updated HM input to get programs.herdr option.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 modules/home/programs/herdr/default.nix exists and imported
- [x] #2 homeSetup.programs.herdr enabled on nixos host
- [x] #3 nixos-rebuild switch succeeds and eval shows programs.herdr.enable=true
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Verified: module file exists+imported, nixos host enabled, eval true, switch succeeded, which herdr=/etc/profiles/per-user/thein3rovert/bin/herdr
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Added homeSetup.programs.herdr module (mutableSettings, onboarding=false), enabled on nixos host, updated HM to 2026-11-10, switch succeeded.
<!-- SECTION:FINAL_SUMMARY:END -->
