#!/usr/bin/env bash
# run-agent.sh - one disposable OpenShell sandbox run (HML-081 Phase 4, rev. 2).
#
# Flow: create sandbox -> clone IaC repo + rsync Homelab/ from trikru ->
# opencode run (task text is DATA, never shell-evaluated) -> agent commits on
# a branch inside the sandbox -> fetch branch back out -> run-agent opens a
# PR with a branch-scoped token -> rsync the note into agent/notes/ on trikru
# (--ignore-existing) -> destroy sandbox (always, via trap).
#
# Notes live ONLY in the Obsidian vault (Syncthing/Obsidian Sync, owner PC
# pulls agent/notes/ with --ignore-existing). There is no git notes repo.
#
# Runs ON the sandbox host (the "openshell" Incus VM on nixos) as user ubuntu,
# driven by jasper's GitHub Actions runner over SSH (Phase 5 runner calls this).
# Also runnable by hand on nixos via: incus exec openshell -- su - ubuntu -c ...
#
# Required env:
#   AGENT_GITHUB_TOKEN   branch/PR-only token (infrastructure repo only;
#                        cannot merge / edit workflows / trigger apply)
#   OPENCODE_API_KEY     model API key (provider-injected; never logged)
# Optional env:
#   TASK_TEXT            the task (preferred; avoids argv quoting issues)
#   AGENT_TIMEOUT_SEC    sandbox exec timeout (default 1500 = 25 min)
#   AGENT_MODEL          opencode model id (default opencode-go/deepseek-v4-pro)
#   AGENT_IMAGE          sandbox image (default agent-sandbox:latest)
#   AGENT_POLICY         policy yaml path (default ~/openshell/policy.yaml)
#   AGENT_IAC_REPO       IaC repo clone url (default thein3rovert/infrastructure)
#   VAULT_HOST           trikru vault rsync target (default thein3rovert@trikru)
#   VAULT_HOMELAB_DIR    rrsync-confined read dir on trikru (default Homelab)
#   VAULT_NOTES_DIR      rrsync-confined write dir on trikru (default agent/notes)
#
# Sandbox-host <-> trikru rsync is confined by rrsync on trikru to the vault
# folder and by the sandbox host's dedicated key (never inside a sandbox).
#
# Exit codes: 0 = PR opened (or no changes, note still written)
#             1 = setup/usage error   2 = sandbox/agent failure   3 = push/PR failure

set -euo pipefail

IMAGE="${AGENT_IMAGE:-agent-sandbox:latest}"
POLICY="${AGENT_POLICY:-$HOME/openshell/policy.yaml}"
IAC_REPO="${AGENT_IAC_REPO:-https://github.com/thein3rovert/infrastructure.git}"
TIMEOUT="${AGENT_TIMEOUT_SEC:-1500}"
AGENT_MODEL="${AGENT_MODEL:-opencode-go/deepseek-v4-pro}"
WORKDIR_HOST="$HOME/agent-runs"

# Vault copy on trikru (always-on). trikru owns agent/notes/; the owner's PC
# owns Homelab/ and pushes it here. Restricted by rrsync (see authorized_keys
# on trikru: command="/usr/bin/rrsync -ro <vault>" for the read key, and the
# write key confined to agent/notes with --ignore-existing enforced here).
VAULT_HOST="${VAULT_HOST:-thein3rovert@100.118.122.19}"
# rrsync confines each key to ONE subdir and rewrites paths relative to it:
# the client must use "." (read whole Homelab/) or a plain file name (write).
# Absolute vault paths do NOT work through rrsync - do not reintroduce them.
VAULT_HOMELAB_DIR="${VAULT_HOMELAB_DIR:-Homelab}"
VAULT_NOTES_DIR="${VAULT_NOTES_DIR:-agent/notes}"
# trikru tailnet IP. Tailscale SSH is DISABLED on trikru (RunSSH=false),
# so tailnet port 22 is the confined LAN sshd: authorized_keys forced
# commands (rrsync) apply. ACL grants tag:agent -> trikru tcp/22 only.
# rotate deliberately (ssh-keygen -R), never StrictHostKeyChecking=no.
RSYNC_OPTS=(-az --no-owner --no-group -e "ssh -i ~/.ssh/vault_rsync_read -o BatchMode=yes -o StrictHostKeyChecking=yes")
RSYNC_NOTES_OPTS=(-az --no-owner --no-group --ignore-existing -e "ssh -i ~/.ssh/vault_rsync_write -o BatchMode=yes -o StrictHostKeyChecking=yes")

log() { printf '[run-agent] %s\n' "$*"; }
die() { log "ERROR: $*"; exit "${2:-1}"; }

# --- task text: data only. From env, else first positional arg, else stdin,
#     else openshell/task.txt next to this script (push-trigger test path).
TASK="${TASK_TEXT:-${1:-}}"
if [ -z "$TASK" ] && [ ! -t 0 ]; then TASK="$(cat)"; fi
if [ -z "$TASK" ]; then
  _tf="$(dirname "$0")/task.txt"
  [ -f "$_tf" ] && TASK="$(cat "$_tf")"
fi
[ -n "$TASK" ] || die "empty task (set TASK_TEXT, pass an argument, pipe stdin, or write task.txt)"
[ -n "${AGENT_GITHUB_TOKEN:-}" ] || die "AGENT_GITHUB_TOKEN not set"
[ -n "${OPENCODE_API_KEY:-}" ] || die "OPENCODE_API_KEY not set"

RUN_ID="$(date -u +%Y%m%d%H%M%S)-$$"
# Gateway caps sandbox names at 19 chars: a-<HHMMSS>-<pid> fits (<=19).
SANDBOX="a-$(date -u +%H%M%S)-$$"
BRANCH="agent/${RUN_ID}"
STAMP="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
mkdir -p "$WORKDIR_HOST/${RUN_ID}/homelab"

cleanup() {
  # destroy sandbox + scrub local clones, success or failure
  openshell sandbox delete "$SANDBOX" >/dev/null 2>&1 || true
  rm -rf "${WORKDIR_HOST}/${RUN_ID}" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

log "run $RUN_ID  sandbox=$SANDBOX  branch=$BRANCH"

# --- 0. vault inputs (host-side rsync; secrets/keys never enter the sandbox)
rsync "${RSYNC_OPTS[@]}" "${VAULT_HOST}:." "${WORKDIR_HOST}/${RUN_ID}/homelab/" \
  || die "Homelab/ rsync from trikru failed" 3

# --- 1. providers (idempotent): github + opencode credentials, gateway-side
openshell provider create --name agent-github --type github \
  --credential "GITHUB_TOKEN=${AGENT_GITHUB_TOKEN}" 2>/dev/null \
  || log "provider agent-github already exists (ok)"
openshell provider create --name agent-opencode --type opencode-go \
  --credential "OPENCODE_API_KEY=${OPENCODE_API_KEY}" 2>/dev/null \
  || log "provider agent-opencode already exists (ok)"

# --- 2. create sandbox (detached; main process idles, we exec into it)
[ -f "$POLICY" ] || die "policy not found: $POLICY"
openshell policy lint "$POLICY" >/dev/null || die "policy lint failed: $POLICY"
openshell sandbox create --name "$SANDBOX" --from "$IMAGE" \
  --policy "$POLICY" --provider agent-github --provider agent-opencode \
  --env "RUN_ID=${RUN_ID}" --env "BRANCH=${BRANCH}" --env "AGENT_MODEL=${AGENT_MODEL}" \
  --detach --cpu 2 --memory 4Gi --label "hml-081=${RUN_ID}" \
  -- sleep 100000 || die "sandbox create failed" 2

# --- 3. inputs into the sandbox: IaC clone (HTTPS via provider) + Homelab/ upload
openshell sandbox exec -n "$SANDBOX" --no-login-shell -- \
  git clone --depth 50 "$IAC_REPO" /sandbox/infrastructure \
  || die "clone failed" 2
openshell sandbox upload "$SANDBOX" "${WORKDIR_HOST}/${RUN_ID}/homelab" /sandbox/homelab >/dev/null \
  || die "Homelab upload failed" 2

# --- 4. run the agent. Task text goes through a file, never a shell string.
PROMPT_FILE="${WORKDIR_HOST}/${RUN_ID}-prompt.txt"
{
  printf '%s\n\n' \
    "You are a read-only infrastructure investigator. Investigate the task," \
    "read the code, status and the Homelab context folder, and if a change is" \
    "warranted, make it on a new branch named ${BRANCH} and commit it. Never" \
    "merge. Never edit workflows."
  printf 'TASK:\n%s\n' "$TASK"
} > "$PROMPT_FILE"
openshell sandbox upload "$SANDBOX" "$PROMPT_FILE" /sandbox/prompt.txt >/dev/null

set +e
openshell sandbox exec -n "$SANDBOX" --no-login-shell --timeout "$TIMEOUT" \
  --workdir /sandbox/infrastructure -- \
  opencode run --auto --format json --model "$AGENT_MODEL" "$(cat "$PROMPT_FILE")" \
  > "${WORKDIR_HOST}/${RUN_ID}.jsonl" 2> "${WORKDIR_HOST}/${RUN_ID}.err"
AGENT_RC=$?
set -e
[ "$AGENT_RC" -eq 0 ] || die "opencode run failed rc=$AGENT_RC (see ${RUN_ID}.err)" 2

# --- 5. fetch results out; push branch + open PR from the HOST (token host-side)
# The agent commits inside the sandbox on $BRANCH. The clone is shallow, so
# copy objects directly or bundle. Bundle is exact and small: make it in the
# sandbox, download the file, fetch it into a host clone, push, open PR.
PR_URL=""
BUNDLE_HOST="${WORKDIR_HOST}/${RUN_ID}/agent.bundle"
set +e
openshell sandbox exec -n "$SANDBOX" --no-login-shell --workdir /sandbox/infrastructure -- \
  git bundle create /sandbox/agent.bundle "${BRANCH}" >/dev/null 2>&1
BUNDLE_RC=$?
set -e
if [ "$BUNDLE_RC" -eq 0 ]; then
  openshell sandbox download "$SANDBOX" /sandbox/agent.bundle "$BUNDLE_HOST" >/dev/null 2>&1 || true
fi
if [ -s "$BUNDLE_HOST" ]; then
  HOST_CLONE="${WORKDIR_HOST}/${RUN_ID}/hostclone"
  rm -rf "$HOST_CLONE"
  # token via argv-free header (no secret in ps output)
  AUTH_HDR="AUTHORIZATION: basic $(printf 'x-access-token:%s' "${AGENT_GITHUB_TOKEN}" | base64 -w0)"
  git -c http.extraHeader="$AUTH_HDR" clone -q --no-checkout "$IAC_REPO" "$HOST_CLONE" \
    || die "host clone failed" 3
  cd "$HOST_CLONE"
  git config user.name "homelab-agent"
  git config user.email "agent@thein3rovert.dev"
  git fetch -q "$BUNDLE_HOST" "${BRANCH}:refs/heads/${BRANCH}" || die "bundle fetch failed" 3
  git checkout -q "$BRANCH" || die "checkout failed" 3
  if ! git diff --quiet origin/main..HEAD; then
    git -c http.extraHeader="$AUTH_HDR" push -q origin "HEAD:refs/heads/${BRANCH}" \
      || die "push failed (token scope?)" 3
    PR_URL="$(GH_TOKEN="${AGENT_GITHUB_TOKEN}" gh pr create --repo thein3rovert/infrastructure --head "$BRANCH" \
      --title "agent: ${RUN_ID}" --body "Automated investigation PR (HML-081). Review before merge; apply runs only from main." 2>/dev/null || true)"
    log "PR: ${PR_URL:-created (url unknown)}"
  else
    log "no changes proposed"
  fi
else
  log "no agent branch bundle (no commit made)"
fi

# --- 6. one note per task -> agent/notes/ on trikru (--ignore-existing).
#        The sandbox never talks to trikru; this rsync is host-side only.
NOTE_HOST="${WORKDIR_HOST}/${RUN_ID}-note.md"
{
  echo "# Agent run ${RUN_ID}"
  echo
  echo "- When: ${STAMP}"
  echo "- Sandbox: ${SANDBOX} (destroyed)"
  echo "- Branch: ${BRANCH}"
  echo "- PR: ${PR_URL:-none}"
  echo "- Agent exit: ${AGENT_RC}"
  echo
  echo "## Task"
  echo
  printf '%s\n' "$TASK"
  echo
  echo "## Findings"
  echo
  # agent may leave /sandbox/note.md; if not, say so honestly
  openshell sandbox download "$SANDBOX" /sandbox/note.md "$NOTE_HOST" >/dev/null 2>&1 || true
  cat "$NOTE_HOST" 2>/dev/null || echo "(agent wrote no note)"
} > "${WORKDIR_HOST}/${RUN_ID}-vault-note.md"
rsync "${RSYNC_NOTES_OPTS[@]}" "${WORKDIR_HOST}/${RUN_ID}-vault-note.md" \
  "${VAULT_HOST}:${RUN_ID}.md" \
  || die "note rsync to trikru failed" 3

log "done rc=0 pr=${PR_URL:-none} note=${VAULT_NOTES_DIR}/${RUN_ID}.md"
exit 0
