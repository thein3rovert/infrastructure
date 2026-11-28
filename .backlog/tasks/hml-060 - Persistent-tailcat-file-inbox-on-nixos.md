---
id: HML-060
title: Persistent tailcat file inbox on nixos
status: Done
assignee: []
created_date: '2026-11-24 17:54'
labels:
  - tailcat
  - nixos
dependencies: []
modified_files:
  - modules/home/systemd/tailcat-inbox/default.nix
  - modules/home/systemd/default.nix
  - modules/flake/overlays.nix
  - hosts/nixos/home.nix
  - hosts/nixos/configuration.nix
  - flake.nix
  - flake.lock
priority: medium
type: feature
ordinal: 78000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Samad wants an always-up tailcat drop-box on the nixos host so his other machines can send files anytime without Tailscale installed. One-off tailcat recv test already succeeded; now make it declarative and persistent with a stable address.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 tailcat-inbox user service is defined and enabled for the nixos host
- [ ] #2 inbox directory is created automatically on service start
- [ ] #3 a stable saved key is generated once and reused across restarts
- [ ] #4 service restarts on failure and starts with default.target
- [ ] #5 service keeps running without an active login session
- [ ] #6 flake evaluates clean for nixosConfigurations.nixos
<!-- AC:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Added home-manager user service tailcat-inbox (recv --accept-dirs --log into ~/Documents/project/tailcat-inbox) with saved default key via --fixed-region, exposed pkgs.tailcat through flake-input overlay, enabled service in hosts/nixos/home.nix, and set linger=true. Evaluated clean; left rebuild and secret retrieval to Samad.
<!-- SECTION:FINAL_SUMMARY:END -->
