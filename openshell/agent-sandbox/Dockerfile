# Agent sandbox image for OpenShell (HML-081 Phase 4).
# Base: the same Ubuntu 24.04 the gateway already pulled for default sandboxes.
# Build on the sandbox host (nixos Incus VM "openshell"):
#   docker build -t agent-sandbox:latest -f agent-sandbox/Dockerfile agent-sandbox/
# OpenShell runs it as uid 1000 (policy process.run_as_user); no root inside.
# Tools are baked here so sandbox runs never need apt/network at task time.

FROM nvcr.io/nvidia/base/ubuntu:24.04

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl git jq python3 openssh-client \
 && rm -rf /var/lib/apt/lists/*

# OpenCode (pinned; bump deliberately). Binary expected at /usr/local/bin/opencode.
# TODO(Phase 4 spike): confirm install method (curl script vs tarball) and
# version available on the sandbox host; keep sha256 check if tarball.
RUN curl -fsSL https://opencode.ai/install | bash -s -- --version 1.2.27 || true

USER 1000:1000
WORKDIR /sandbox
