---
labels:
  - kestra
  - cicd
  - homelab
id: doc-005
title: Ephemeral CI/CD Execution Platform with Kestra
type: guide
created_date: '2026-10-17 20:18'
---
# Project Plan: Ephemeral CI/CD Execution Platform with Kestra

## Current homelab context (2026-10-17)
- Kestra server standalone on Marcus (192.168.0.x / 100.94.20.21, 7.4GB RAM, now 5.2GB free after k3s-server VM stopped). Memory bumped 2048m -> 4096m.
- k3s cluster: lincoln, raven (thein3rovert .50, 2c/4GB each) + octavia (113/.113, 100.106.96.97, mount-weather template 9002 ubuntu-22.04-mw, rebuilt 9001 on .50). k3s-server (Marcus Incus) drained + deleted. Traefik longhorn/argocd/linkding switched from 100.85.190.19 to octavia 100.106.96.97.
- Proxmox cluster iv3-homelab: thein3rovert .50 (KVM OK, 23GB) + mount-weather .20 (no KVM/VT-x off, LXC only). Local-lvm local-only, no shared storage. Templates must exist per-node.
- Terraform prod manages Proxmox VMs/LXC + GCP. Ansible playbooks repo has tailscale role (used for octavia).
- Goal: GitHub -> Actions -> Kestra API -> persistent worker -> ephemeral Docker -> cleanup, keep control plane / execution separate, future microVM backend.

## Decision: worker hosting
- Use dedicated VM on thein3rovert .50 (KVM works, has room), not LXC (nesting messy, weaker isolation for untrusted CI). Mount-weather can't do KVM until VT-x enabled in BIOS, migrate later if needed.
- microvm.nix evaluated (NixOS MicroVMs, Firecracker/cloud-hypervisor, declarative flakes) - perfect fit for Phase 10, not Phase 1. Kestra speaks Docker natively, microVM-first needs custom glue.

## Objective
Build self-hosted CI/CD: GitHub Actions triggers, Kestra orchestrates, persistent worker executes in temporary Docker containers, clean env per job, removed after. Allow future microVM backend without redesign.

## Architecture
GitHub repo -> GitHub Actions -> Kestra API -> Kestra worker -> ephemeral Docker on dedicated VM -> results + cleanup.
Components: GitHub, Actions, Kestra server (Marcus), persistent worker (new VM .50), Docker engine, versioned images (terraform/ansible/base), artifact storage, secrets (Vault, avoid outage-single-point).

## Phases 1-10 (from user plan)
Phase 1 repo/infra design, Phase 2 persistent worker, Phase 3 ephemeral exec proof, Phase 4 versioned images, Phase 5 GitHub Actions integration, Phase 6 Terraform CI (fmt/init/validate/plan, no auto-apply prod), Phase 7 Ansible/testing, Phase 8 secrets/isolation/reliability, Phase 9 ops docs, Phase 10 microVM backend eval (Firecracker via microvm.nix).

## Engineering rules
Prefer built-ins, declarative, small commits, no Docker/Proxmox API to untrusted jobs, no secrets/state in git, test failure/cleanup, pin versions, no destructive changes without approval.

## Initial milestone
Ephemeral shell execution triggered from GitHub Actions: inspect env, confirm worker/Docker runner, run shell in temp container, verify logs/exit/cleanup, trigger from Actions, document.

## Related tasks
- HML-045 (k3s-server Marcus -> octavia) done except Marcus VM cleanup check.
