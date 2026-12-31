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

# OpenCode v2.7.0 (pinned). The installer script installs to ~/.opencode/bin
# of the BUILD user; the sandbox runs as uid 1000, so copy the binary to a
# neutral path. Verified 2026-12-31: `bash install.sh --no-modify-path`
# works on this base; release tarball opencode-linux-x64-baseline.tar.gz
# contains a bare `opencode` binary.
# TODO(Phase 4): pin sha256 for the tarball once version is frozen.
ARG OPENCODE_VERSION=2.7.0
RUN curl -fsSL https://opencode.ai/install -o /tmp/install.sh \
 && bash /tmp/install.sh --no-modify-path --version ${OPENCODE_VERSION} \
 && install -m 0755 ~/.opencode/bin/opencode /usr/local/bin/opencode \
 && rm -rf ~/.opencode /tmp/install.sh

USER 1000:1000
WORKDIR /sandbox
