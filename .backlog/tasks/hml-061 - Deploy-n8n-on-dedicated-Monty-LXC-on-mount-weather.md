---
id: HML-061
title: Deploy n8n on dedicated Monty LXC on mount-weather
status: Done
assignee: []
created_date: '2026-11-27 14:59'
updated_date: '2026-11-27 16:07'
labels:
  - n8n
  - homelab
  - proxmox
dependencies: []
priority: high
ordinal: 79000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Personal automations need an always-on home after n8n was disabled on the nixos host. A dedicated NixOS LXC on mount-weather isolates n8n uptime from desktop reboots and gives a clean place to run the new n8n Agents feature.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 n8n serves traffic from Monty LXC on mount-weather
- [ ] #2 n8n runs current upstream image with Agents available
- [ ] #3 Config is declarative NixOS with persistent data
<!-- AC:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Monty LXC 107 on mount-weather runs n8n 2.49.8 container (Agents included) on internal runner mode with desktop postgres over Tailscale. All phases deployed and verified end to end.
<!-- SECTION:FINAL_SUMMARY:END -->
