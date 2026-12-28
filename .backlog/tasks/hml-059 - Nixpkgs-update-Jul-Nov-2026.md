---
id: HML-059
title: Nixpkgs update Jul-Nov 2026
status: Done
assignee:
  - '@thein3rovert'
created_date: '2026-11-13T21:39:00Z'
updated_date: '2026-12-28T14:24:22Z'
field_updated_at:
  content: '2026-12-28T14:24:22.465Z'
  status: '2026-12-28T14:24:22.719Z'
labels: []
dependencies: []
ordinal: 77000
workflow_history:
  - at: '2026-12-28T14:23:52Z'
    checked: {ac: [1, 2]}
  - at: '2026-12-28T14:24:22Z'
    checked: {ac: [3]}
  - at: '2026-12-28T14:24:22Z'
    from: In Progress
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Bump nixpkgs e7a3ca (Jul 11) to d4f25a3 (Nov 11) on update branch. Rebuild all hosts, fix dependency breakage as subtasks.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 nix flake update nixpkgs on update branch
- [x] #2 nixos-rebuild succeeds for nixos(management) host
- [x] #3 breakage tracked as per-fix commits and task notes
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. Fast-forward update_flake_lock_action to main (main = rollback point)
2. Baseline-eval all hosts on old lock
3. nix flake update (all inputs)
4. Eval + build all 9 nixosConfigurations and HM config, per host (--max-jobs 2) to avoid nix-daemon OOM
5. Fix breakage on branch, one commit per fix, with user decisions on removals
6. Rebase onto main after HML-076, rebuild all targets
7. Switch nixos (laptop), fix xdg-desktop-portal 1.22 regression, reboot
8. Deploy bellamy via devShell colmena 0.7 and verify
9. Fast-forward main and push
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Branch update_flake_lock_action fast-forwarded to main 7d3d07f (main = rollback). Baseline: all 9 hosts + HM eval OK on old lock.
`nix flake update` (all inputs): root nixpkgs 2026-07-11 -> 2026-12-24 (cdaea04), home-manager -> 2026-12-24.
Breakage fixed (eval):

- services.journald.extraConfig removed -> settings.Journal (profiles/server, profiles/vps); bellamy/octavia
- pomodoro-gtk removed from nixpkgs -> dropped (cli, apps lists); nixos
- python312Packages.pip pulled sphinx 9.2 (no py3.12) -> python3Packages.pip; nixos
- ttf_bitstream_vera renamed -> ttf-bitstream-vera; nixos
- minio-client removed from nixpkgs -> replaced by awscli + aws-cli garage profile on bellamy, dropped on nixos (already had aws-cli). Per user: also removed dead MinIO server module, minio-client profile, networkMap.s3, servicePorts.minio, minio/minio_id/minio_secret agenix secrets, secrets/minio-env.age. Garage secrets (stored under minio-client/ path in secrets repo) kept.
  Not touched (live infra): terraform cloudflare minio DNS records, terraform docker-labs backend, ansible backup role minio_alias.
  All 9 hosts + HM eval OK after fixes; full build running.

First full parallel build (all 10 targets at once) OOM-killed nix-daemon (~9GB RSS) during substitution; no derivation failures. Restarted per-host sequentially with --max-jobs 2, max-substitution-jobs 4.

Sequential build: nixos failed on gnustep-base (upstream break) via hardware.enableAllFirmware -> facetimehd-calibration -> unar. Host is GMKtec NucBox G3 Plus (Realtek rtw89 Wi-Fi, Realtek BT) -> switched to enableRedistributableFirmware (linux-firmware kept). Swapped flake ragenix for cached pkgs.ragenix. nodejs 24/26 "will be built" was a transient cache miss; both are standard cached builds, no change needed. nixos plan dropped 1777 -> 943 drvs (468 are bun2nix tarball fetches).
Commits: a015801 lock, dcae1ac journald, 14daeb3 pkg removals, ccc7fc2 MinIO->awscli, 7fa1a27 ragenix+firmware.

Build round 2/3: finn, marcus, monty, zeke, bellamy, emori, octavia, roan, hm OK.
More upstream breaks fixed: obsidian-headless pnpm hash (9ae533c); uutils-findutils dropped, emori/roan documentation.doc off, tauon removed (6f0adbd); television + search-files alias removed (96b79f2). Added colmena + thein3rovert Cachix to nixos nix.settings extra-substituters (separate commit).

Paused 2026-12-26 at user request: final nixos build stopped (10/555 started, interrupted, not a failure). Resume: nix build --max-jobs 2 --option max-substitution-jobs 4 .#nixosConfigurations.nixos.config.system.build.toplevel. Then switch decision + push (needs force-push, ask first).

2026-12-28: HML-076 work landed on main (7 commits). Rebased update_flake_lock_action onto main 5b82fad (clean; 3 duplicate HML-076 commits skipped). Safety ref: backup/update-before-rebase-1228. All 10 targets eval OK; full sequential build restarted (nixos first).

2026-12-28: full build OK for all 10 targets on rebased branch (nixos 42 min incl. re-fetch after nightly nix-gc deleted unrooted outputs; others <1 min each). GC roots in ~/.cache/nixos-update-roots/. Not yet switched/deployed; no subtasks were created (breakage fixed inline, one commit per fix).

Pre-switch closure diff (nixos, /run/current-system 26.11.20260711 -> 27.05.20261224): 1009 changed, 139 added, 199 removed; 24.4 -> 22.5 GiB.
Core: kernel 6.18.38->6.18.71, systemd 261->262.2, glibc 2.42->2.44, nix 2.34.8->2.35.6, linux-firmware 20260622->20261124, mesa 26.1->26.3.
Desktop: hyprland 0.55.4->0.57.2 (hyprland-qtutils -> hyprland-guiutils), waybar 0.16, kitty 0.51, zen 1.28b, vscode 1.151, GDM unchanged.
Services: incus 7.7->7.8, garage 2.3->2.6, postgresql 17.10->17.12, podman 5.8->6.2 (cni-plugins, runc dropped; netavark/crun default), tailscale 1.106, traefik 3.8.
Tools: backlog 1.48->2.0.6, python 3.12 removed, rust 1.100, node 24.24/26.15, terraform 1.17.
Removed by choice: minio-client, television, tauon, uutils-findutils, unfree Broadcom/MacBook/Xbox firmware. Upstream: evince, gtk2.
Watch-outs: (1) backlog 2.0 rewrites .backlog on first command, then run backlog init; MCP server removed in 2.0 -> drop backlog MCP entry from ~/.config/opencode/opencode.json; doc update -> doc edit; JSON schema 2. (2) rollback after switch: incus 7.8 (and possibly garage 2.6) may upgrade data one-way. (3) check hyprctl configerrors after login. (4) check podman containers come back.

2026-12-28: switched nixos to 27.05.20261224. First switch exit 4: user unit xdg-desktop-portal failed (1.20.4 -> 1.22.1 added Requisite=graphical-session.target; hand-written hyprland.lua never activated it). Fixed with HM homeSetup.systemd.hyprland-session (d35b08a) + start line in ~/.config/hypr/hyprland.lua (backup hyprland.lua.bak-portal-20261228). Second switch clean; portal active, ScreenCast/FileChooser/Screenshot respond. No failed system units. Pending: reboot for kernel 6.18.71, backlog 2.0 migration, server deploys, merge to main.

2026-12-28: laptop rebooted onto kernel 6.18.71; portal auto-starts via hyprland-session (fresh login verified). Deployed bellamy with devShell colmena 0.7 (colmena apply --on bellamy switch, 122s, exit 0): system 27.05pre-git, no failed units, podman 6.2.1/netavark, all 9 containers up incl. polaris-now, networks podman+polaris; public sites 200/302 (blog, /now, glance, memos, freshrss, linkding, uptime-kuma). Leftover orphaned-r4748...socket (pre-deploy transient, no Listen) is harmless, clears on reboot. Legacy in-repo secrets/ removed by user (13120a7).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Updated all flake inputs (nixpkgs 2026-07-11 -> 2026-12-24) on update_flake_lock_action, fixed the breakage and fast-forwarded main (pushed 803288a).

Fixes (one commit each): journald extraConfig -> settings.Journal; removed/renamed packages (pomodoro-gtk, py3.12 pip, ttf-bitstream-vera, tauon, television, uutils-findutils); MinIO removed and mc replaced with awscli for Garage; cached pkgs.ragenix; enableRedistributableFirmware (dropped facetimehd/unar/gnustep); obsidian-headless pnpm hash; docs off on emori/roan; colmena + personal Cachix caches; hyprland-session target for xdg-desktop-portal 1.22.

Verification: all 9 nixosConfigurations + HM build. Laptop switched, rebooted on kernel 6.18.71, no failed units, portal ScreenCast/FileChooser/Screenshot respond, incus/garage/postgres/traefik/podman up. bellamy deployed (colmena exit 0): no failed units, podman 6.2.1, 9 containers up, public sites 200/302 incl. blog /now.

Follow-ups: deploy emori, finn, marcus, monty, octavia, roan, zeke; HML-070 (drop nixpkgs-incus); MinIO leftovers in terraform (cloudflare DNS, docker-labs backend) and ansible backup role; optional bellamy reboot for new kernel; go-1.27.4/xwayland compiled locally (flake inputs with own nixpkgs). Breakage was tracked as per-fix commits + notes, not subtasks (AC #3).
<!-- SECTION:FINAL_SUMMARY:END -->
