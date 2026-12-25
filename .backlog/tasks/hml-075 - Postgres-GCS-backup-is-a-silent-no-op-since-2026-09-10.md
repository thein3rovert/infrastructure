---
id: HML-075
title: Postgres GCS backup is a silent no-op since 2026-09-10
status: To Do
assignee: []
created_date: '2026-12-25 10:44'
labels:
  - backup
  - kestra
  - bug
dependencies: []
priority: high
type: bug
ordinal: 97000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
ops.backup/postgres-backup reports SUCCESS, but every postgres-gcs-backup role task is skipped. The newest objects in gs://iv3-infra-us-prod/postgres-backups/ (forgejo, kaneo, kestra, n8n .sql.gz) are dated 2026-09-10. Cause: playbooks commit 29e1108 (2026-09-09, role reorganisation plb-007) gated roles in playbooks/site.yml on enabled_roles, but nixos_host in inventory/localhost.yml (used by this flow) has no enabled_roles containing postgres-gcs-backup. The flow's verify_backup_in_gcs only checks that the files exist, not how old they are, so the failure stayed hidden. Fix lives in the thein3rovert/playbooks repo plus the verify step in kestra/production/backup/postgres-backup.yml.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 nixos_host in the playbooks localhost inventory enables postgres-gcs-backup; a run uploads fresh .sql.gz objects for every database
- [ ] #2 verify_backup_in_gcs fails if any expected backup object is older than ~26h
- [ ] #3 A manual postgres-backup run produces objects dated today and SUCCESS; homelab-services-backup checked for the same enabled_roles gap
<!-- AC:END -->
