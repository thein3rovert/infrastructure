---
id: HML-053
title: Split terraform prod main.tf (595 lines) into domain files
status: To Do
assignee: []
created_date: '2026-11-01 21:09'
labels: []
dependencies: []
ordinal: 68000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
terraform/envs/prod/main.tf is 595 lines and growing. Split by domain and collapse repeats with for_each so adding the forgejo-runner LXC is 8 lines not 40.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 main.tf no longer holds all proxmox+gcp resources
- [ ] #2 terraform validate passes after each phase
- [ ] #3 terraform plan shows zero changes after each phase
<!-- AC:END -->
