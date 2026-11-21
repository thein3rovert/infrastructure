---
id: HML-055
title: Fix Forgejo SSH on 2222 (dead Traefik route + closed firewall)
status: Done
assignee: []
created_date: '2026-11-01 22:48'
updated_date: '2026-11-01 22:59'
labels: []
dependencies: []
ordinal: 73000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
ssh.thein3rovert.dev:2222 blackholes: routers.ssh is an HTTP router with Host() rule on 443 for a service that is never defined, firewall only opens 80/443. Forgejo already listens on *:2222, so delete the dead route and open the port.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 routers.ssh HTTP block removed
- [x] #2 firewall allows 2222
- [x] #3 ssh -p 2222 git@ssh.thein3rovert.dev answers with Forgejo greeting
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. Delete routers.ssh HTTP block. 2. Open 2222 in firewall. 3. Commit, no push. User deploys bellamy + tests.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Fix committed locally, not pushed. Awaiting bellamy deploy + ssh test.

Verified live: dead route deleted + firewall [22 80 443 2222] confirmed by nix eval; bellamy deployed by user; ssh handshake succeeds. Correction to AC3: SSH user must be forgejo@, not git@ — Forgejo rejects git ('must use forgejo for all git operations', per server log). Greeting confirmed: 'Hi there, thein3rovert!'. thein3rovert-docker repo pushed over the SSH remote.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Deleted dead Traefik ssh HTTP route, opened firewall 2222 direct to Forgejo (*:2222). SSH verified end-to-end with forgejo@ user; repo push works.
<!-- SECTION:FINAL_SUMMARY:END -->
