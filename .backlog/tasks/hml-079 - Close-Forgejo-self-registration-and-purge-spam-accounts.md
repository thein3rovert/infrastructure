---
id: HML-079
title: Close Forgejo self-registration and purge spam accounts
status: Done
assignee:
  - '@thein3rovert'
created_date: '2026-12-28T16:33:12Z'
updated_date: '2026-12-28T16:38:21Z'
field_updated_at:
  content: '2026-12-28T16:38:21.255Z'
  status: '2026-12-28T16:38:21.255Z'
labels:
  - forgejo
  - bellamy
  - security
dependencies: []
modified_files:
  - modules/nixos/services/cicd/forgejo/default.nix
ordinal: 100000
workflow_history:
  - at: '2026-12-28T16:33:12Z'
    status: In Progress
  - at: '2026-12-28T16:36:32Z'
    checked: {ac: [1, 2]}
  - at: '2026-12-28T16:38:21Z'
    from: In Progress
    status: Done
    checked: {ac: [3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
code.thein3rovert.dev had open registration (no [service] section in app.ini: DISABLE_REGISTRATION=false, no captcha, no email confirmation). Bots registered 6 accounts between 2026-05-11 and 2026-12-12 (IDs 2-7: mxysdnmjve, pfzzllorzj, ywvpfzqwpx, kjifzfwkdf, nabn79ef1e, vstr-es-9108); vstr-es-9108 published a public Spanish SEO-spam repo linking to 'Vistrel'. Read-only audit: no admin, SSH/GPG keys, tokens, OAuth apps, Actions runs, packages, issues, comments, collaborations or access on other repos. Active runners (4, 5) are user-scoped to thein3rovert; the global runner 3 is deleted and was never online.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Forgejo config sets service.DISABLE_REGISTRATION = true and is deployed to bellamy
- [x] #2 Sign-up page refuses registration and the Register link is gone
- [x] #3 The 6 spam accounts and their repo are purged; only thein3rovert remains
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. forgejo module: service.DISABLE_REGISTRATION = true (replace commented block)
2. Deploy bellamy via devShell colmena; verify app.ini + /user/sign_up
3. Re-list users, then forgejo admin user delete --purge for IDs 2-7 (names checked)
4. Verify users/repos in DB and public API
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Deployed service.DISABLE_REGISTRATION = true to bellamy: app.ini [service] has it, /user/sign_up says "Registration is disabled", no Register link, POST /user/sign_up -> 403. Purged IDs 2-7 with forgejo admin user delete --id N --username NAME --purge (id+name must match), all rc=0. After: CLI and DB list only thein3rovert, 5 repos (all thein3rovert), 0 repos/email rows for deleted IDs, spam repo dir gone from disk, spam repo/user URLs 404, own repos 200. Note: admin account has no 2FA.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Forgejo on bellamy had open self-registration (no [service] section), and bots created 6 accounts since May; one published a Spanish SEO-spam repo. Audit found no keys, tokens, Actions runs, packages, comments or access to other repos, and the only runners are user-scoped. Set service.DISABLE_REGISTRATION = true in the forgejo module and deployed it; sign-up now returns "Registration is disabled" and 403 on POST. Purged the 6 accounts and their repo via the admin CLI; only thein3rovert remains. Follow-up suggestion: enable 2FA on the admin account.
<!-- SECTION:FINAL_SUMMARY:END -->
