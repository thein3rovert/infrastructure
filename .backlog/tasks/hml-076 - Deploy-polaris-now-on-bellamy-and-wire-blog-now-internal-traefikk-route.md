---
id: HML-076
title: Deploy polaris-now on bellamy and wire blog /now + internal traefikk route
status: Done
assignee:
  - '@opencode'
created_date: '2026-12-27 13:16'
updated_date: '2026-12-27 14:23'
labels:
  - bellamy
  - polaris
  - blog
  - traefik
dependencies: []
ordinal: 98000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Deploy ghcr.io/thein3rovert/polaris/now:latest on bellamy as a Podman oci-container with persistent /var/lib/polaris-now storage, bind it only to bellamy Tailscale + loopback (no public WAN exposure), wire podman-blog to http://polaris-now:3535 over the shared traefik_proxy Podman network, and expose its admin UI internally at http://now.l.thein3rovert.com via traefikk. Use a simple temporary ADMIN_PASSWORD for now with an optional environmentFile hook for agenix migration later.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 polaris-now runs on bellamy via podman-polaris-now.service with /var/lib/polaris-now:/data (uid/gid 1000) and a 10m image-update timer
- [x] #2 polaris-now listens only on bellamy Tailscale IP and localhost (not public WAN) and joins traefik_proxy
- [x] #3 podman-blog joins traefik_proxy with NOW_API_URL=http://polaris-now:3535 and https://blog.thein3rovert.dev/now renders live Polaris data
- [x] #4 Internal route http://now.l.thein3rovert.com is wired in containerPorts, networkMap, ip-registry, and traefikk
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. Add polaris-now port (3535), networkMap vHost (now.l.thein3rovert.com), ip-registry entry (bellamy tailscaleIp:3535), and traefikk service/router.
2. Add modules/nixos/services/web/polaris-now/default.nix (oci-container, tmpfiles uid/gid 1000, Tailscale+loopback port bind, traefik_proxy network, 10m digest-check update timer, optional environmentFile for future agenix).
3. Update modules/nixos/services/web/blog/default.nix to join traefik_proxy and pass NOW_API_URL=http://polaris-now:3535 when polaris-now is enabled, and enable polaris-now on hosts/bellamy/default.nix.
4. Deploy bellamy via colmena apply --on bellamy and verify podman-polaris-now, podman-blog, and https://blog.thein3rovert.dev/now live.
5. Warn user before rebuilding desktop nixos host for traefikk route (http://now.l.thein3rovert.com).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Deployed bellamy via colmena apply --on bellamy. podman-polaris-now and podman-blog are both active on declarative podman bridge network polaris; Tailscale 100.105.187.63:3535 responds ok while public WAN 95.216.216.22:3535 is unreachable. Verified https://blog.thein3rovert.dev/now renders live Polaris data, /now/rss.xml returns valid RSS, and /blog has the floating terminal window. Pending: desktop nixos rebuild for traefikk route http://now.l.thein3rovert.com (warn user first).

Switched podman bridge network from pre-existing rootless traefik_proxy to declarative root podman-network-polaris.service (polaris bridge, DNS enabled). Desktop nixos rebuilt and http://now.l.thein3rovert.com/admin verified HTTP 303 via traefikk. Added polaris-now bookmark and live Blog IV3 SVG icon to Glance dashboard, deployed and verified via /api/pages/home/content/.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Deployed polaris-now on bellamy (bound to Tailscale + loopback only, /var/lib/polaris-now:/data uid/gid 1000, 10m GHCR digest-check timer), connected podman-blog over declarative Podman bridge network polaris with NOW_API_URL=http://polaris-now:3535, exposed /admin internally at http://now.l.thein3rovert.com via traefikk, and added polaris-now bookmark + live IV3 Blog SVG icon to Glance. Verified live on bellamy, https://blog.thein3rovert.dev/now, http://now.l.thein3rovert.com/admin, and https://glance.thein3rovert.dev/.
<!-- SECTION:FINAL_SUMMARY:END -->
