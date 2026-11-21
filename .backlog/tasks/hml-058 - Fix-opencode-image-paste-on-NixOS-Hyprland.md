---
id: HML-058
title: Fix opencode image paste on NixOS Hyprland
status: Done
assignee: []
created_date: '2026-11-13 21:08'
updated_date: '2026-11-13 21:08'
labels: []
dependencies: []
ordinal: 76000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Standalone opencode Ctrl+V image paste failed with 'Clipboard read is not supported on this system' while text worked. Root cause: opencode serve/TUI PATH lacked wl-paste (direnv strips per-user bin) and nix-ld lacked Wayland libs for standalone binary host clipboard. Fixed by adding wl-clipboard+xclip to systemPackages and devShell, plus wayland/libxkbcommon/xorg libs to nix-ld. Verified on v2.3.0.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 wl-paste in /run/current-system/sw/bin
- [x] #2 nix-ld includes wayland libs
- [x] #3 image Ctrl+V attaches on Muse model
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Verified: wl-paste system-wide, nix-ld has libwayland-client, user confirmed image paste works on v2.3.0 Muse
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Added wl-clipboard/xclip to system+devShell and Wayland libs to nix-ld; image paste now works.
<!-- SECTION:FINAL_SUMMARY:END -->
