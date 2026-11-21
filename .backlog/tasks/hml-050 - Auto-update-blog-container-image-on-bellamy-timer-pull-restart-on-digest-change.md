---
id: HML-050
title: >-
  Auto-update blog container image on bellamy (timer pull + restart on digest
  change)
status: To Do
assignee: []
created_date: '2026-10-25 18:45'
labels: []
dependencies: []
references:
  - modules/nixos/services/web/blog/default.nix
priority: medium
ordinal: 65000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The blog on bellamy serves theintrovert/blog.thein3rovert.dev:latest via podman-blog.service (oci-containers), which runs with --pull missing. New posts go live only when the image is manually pulled and the service restarted. Add a systemd timer + oneshot in modules/nixos/services/web/blog/default.nix that pulls the image on a schedule (every ~10min) and restarts podman-blog.service only when the digest changed, so merges to master go live automatically.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 blog-image-update.timer exists and is enabled on bellamy after deploy
- [ ] #2 Running blog-image-update.service with an unchanged image does NOT restart podman-blog.service
- [ ] #3 A published image change is picked up within ~15 min without manual steps
<!-- AC:END -->
