---
id: HML-062
title: Pin colmena CLI in devShell from locked flake input
status: Done
assignee: []
created_date: '2026-11-27 15:17'
updated_date: '2026-11-27 15:34'
labels:
  - devshell
  - tooling
dependencies: []
priority: medium
ordinal: 84000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Running colmena via nix shell re-fetches and sometimes rebuilds on every lock bump, blocking deploys. Sourcing it from the already-locked colmena flake input inside the devShell makes it instantly available in nix develop and keeps CLI and hive library versions in sync.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 colmena --version works inside nix develop with no nix shell step
- [x] #2 Packaged CLI version matches the locked colmena flake input
- [x] #3 Default devShell still evaluates with vault and GCP env intact
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. Inspect devShells.nix + locked colmena rev in flake.lock; eval packages attr. 2. Add inputs'.colmena pkg to devShell packages. 3. Verify colmena --version in nix develop + version match + vault/GCP env intact. 4. Commit staged files only, finalize HML-062.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Locked colmena rev 76ba0da exposes packages.x86_64-linux = [colmena, manual, manualFast, manualForceStable]; using inputs'.colmena.packages.colmena in devShells.nix. Note: naive 'nix eval <flake-ref> --apply' resolves the default installable, hiding the real outputs attrset; inspected via builtins.getFlake inputs instead. Verification (nix develop with colmena --version) building in background.

Verified via nix develop (no nix shell step): 'colmena --version' -> Colmena 0.5.0-pre from store path /nix/store/a7sq9wcvn3i5khvqjwi8bblyhgpca0rl-colmena-0.5.0-pre, identical to the locked input's outPath. vault present, VAULT_ADDR=http://vault.l.thein3rovert.com, GOOGLE_CREDENTIALS populated via shellHook. Full devShell build took ~15 min (colmena not in binary cache for this user: untrusted substituter warnings). No colmena apply run; background deploy untouched.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Added inputs'.colmena.packages.colmena to the default devShell packages in modules/flake/devShells.nix. Verified with nix develop: colmena --version reports 0.5.0-pre from the exact locked-input store path, and vault/VAULT_ADDR/GOOGLE_CREDENTIALS remain intact.
<!-- SECTION:FINAL_SUMMARY:END -->
