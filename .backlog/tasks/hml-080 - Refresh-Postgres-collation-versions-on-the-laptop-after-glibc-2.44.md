---
id: HML-080
title: Refresh Postgres collation versions on the laptop after glibc 2.44
status: To Do
assignee: []
created_date: '2026-12-28T16:33:12Z'
labels:
  - postgres
  - nixos
  - maintenance
dependencies: []
ordinal: 101000
workflow_history:
  - at: '2026-12-28T16:33:12Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
After the 2026-12 nixpkgs update, glibc moved to 2.44 but the laptop's PostgreSQL 17.12 databases still record older collation versions: forgejo and n8n 2.40; fyp, kaneo, kestra, postgres and template1 2.42. Postgres warns on every connection. Text indexes built under the old collation can order strings differently, which risks wrong index lookups or unique-constraint misses until they are rebuilt.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Each affected database is reindexed (REINDEX DATABASE) before its collation version is refreshed
- [ ] #2 ALTER DATABASE ... REFRESH COLLATION VERSION run for all 7 databases
- [ ] #3 pg_database shows no datcollversion/actual-version mismatch and connections no longer warn
- [ ] #4 Forgejo, Kestra, Kaneo and n8n still work afterwards
<!-- AC:END -->
