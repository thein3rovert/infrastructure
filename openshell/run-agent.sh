#!/usr/bin/env bash
# run-agent.sh - one disposable OpenShell sandbox run (HML-081 Phase 4).
#
# Flow: create sandbox -> clone IaC repo (read-only investigation) -> opencode
# run (task text is DATA, never shell-evaluated) -> agent commits on a branch
# inside the sandbox -> fetch branch back out -> run-agent opens a PR with a
# branch-scoped token -> write one note -> destroy sandbox (always, via trap).
#
# Runs ON the sandbox host (the "openshell" Incus VM on nixos) as user ubuntu,
# driven by jasper's GitHub Actions runner over SSH (Phase 5 runner calls this).
# Also runnable by hand on nixos via: incus exec openshell -- su - ubuntu -c ...
#
# Required env:
#   AGENT_GITHUB_TOKEN   branch/PR-only token (cannot merge / edit workflows)
#   OPENCODE_API_KEY     model API key (provider-injected; never logged)
# Optional env:
#   TASK_TEXT            the task (preferred; avoids argv quoting issues)
#   AGENT_TIMEOUT_SEC    sandbox exec timeout (default 1500 = 25 min)
#   AGENT_IMAGE          sandbox image (default agent-sandbox:latest)
#   AGENT_POLICY         policy yaml path (default openshell/policy.yaml)
#   AGENT_NOTES_REPO     notes repo (default thein3rovert/agent-notes)
#   AGENT_IAC_REPO       IaC repo clone url (default thein3rovert/infrastructure)
#
# Exit codes: 0 = PR opened (or no changes, note still written)
#             1 = setup/usage error   2 = sandbox/agent failure   3 = push/PR failure

set -euo pipefail

IMAGE="${AGENT_IMAGE:-agent-sandbox:latest}"
POLICY="${AGENT_POLICY:-$HOME/openshell/policy.yaml}"
IAC_REPO="${AGENT_IAC_REPO:-https://github.com/thein3rovert/infrastructure.git}"
NOTES_REPO="${AGENT_NOTES_REPO:-thein3rovert/agent-notes}"
TIMEOUT="${AGENT_TIMEOUT_SEC:-1500}"
WORKDIR_HOST="$HOME/agent-runs"

log() { printf '[run-agent] %s\n' "$*"; }
die() { log "ERROR: $*"; exit "${2:-1}"; }

# --- task text: data only. From env, else first positional arg, else stdin.
TASK="${TASK_TEXT:-${1:-}}"
if [ -z "$TASK" ] && [ ! -t 0 ]; then TASK="$(cat)"; fi
[ -n "$TASK" ] || die "empty task (set TASK_TEXT, pass an argument, or pipe stdin)"
[ -n "${AGENT_GITHUB_TOKEN:-}" ] || die "AGENT_GITHUB_TOKEN not set"
[ -n "${OPENCODE_API_KEY:-}" ] || die "OPENCODE_API_KEY not set"

RUN_ID="$(date -u +%Y%m%d%H%M%S)-$$"
SANDBOX="agent-${RUN_ID}"
BRANCH="agent/${RUN_ID}"
STAMP="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
mkdir -p "$WORKDIR_HOST"

cleanup() {
  # destroy sandbox + scrub the local clone, success or failure
  openshell sandbox delete "$SANDBOX" >/dev/null 2>&1 || true
  rm -rf "${WORKDIR_HOST}/${RUN_ID}" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

log "run $RUN_ID  sandbox=$SANDBOX  branch=$BRANCH"

# --- 1. providers (idempotent): github + opencode credentials, gateway-side
openshell provider create --name agent-github --type github \
  --credential "GITHUB_TOKEN=${AGENT_GITHUB_TOKEN}" 2>/dev/null \
  || log "provider agent-github already exists (ok)"
openshell provider create --name agent-opencode --type opencode \
  --credential "OPENCODE_API_KEY=${OPENCODE_API_KEY}" 2>/dev/null \
  || log "provider agent-opencode already exists (ok)"

# --- 2. create sandbox (detached; main process idles, we exec into it)
[ -f "$POLICY" ] || die "policy not found: $POLICY"
openshell policy lint "$POLICY" >/dev/null || die "policy lint failed: $POLICY"
openshell sandbox create --name "$SANDBOX" --from "$IMAGE" \
  --policy "$POLICY" --provider agent-github --provider agent-opencode \
  --detach --cpu 2 --memory 4Gi --label "hml-081=${RUN_ID}" \
  -- sleep 100000 || die "sandbox create failed" 2

# --- 3. clone IaC repo shallow inside the sandbox (HTTPS via provider token)
openshell sandbox exec -n "$SANDBOX" --no-login-shell -- \
  git clone --depth 50 "$IAC_REPO" /sandbox/infrastructure \
  || die "clone failed" 2

# --- 4. run the agent. Task text goes through stdin, never a shell string.
PROMPT_FILE="${WORKDIR_HOST}/${RUN_ID}-prompt.txt"
{
  printf '%s\n\n' \
    "You are a read-only infrastructure investigator. Investigate the task," \
    "read the code and status, and if a change is warranted, make it on a new" \
    "branch named ${BRANCH} and commit it. Never merge. Never edit workflows." \
    "When done, write a short findings note to /sandbox/note.md with sections:" \
    "Task, Actions, Findings."
  printf 'TASK:\n%s\n' "$TASK"
} > "$PROMPT_FILE"
openshell sandbox upload "$SANDBOX" "$PROMPT_FILE" /sandbox/prompt.txt >/dev/null

set +e
openshell sandbox exec -n "$SANDBOX" --no-login-shell --timeout "$TIMEOUT" \
  --workdir /sandbox/infrastructure -- \
  opencode run --auto --format json "$(cat "$PROMPT_FILE")" \
  > "${WORKDIR_HOST}/${RUN_ID}.jsonl" 2> "${WORKDIR_HOST}/${RUN_ID}.err"
AGENT_RC=$?
set -e
[ "$AGENT_RC" -eq 0 ] || die "opencode run failed rc=$AGENT_RC (see ${RUN_ID}.err)" 2

# --- 5. fetch results out; push branch + open PR from the HOST (token stays host-side)
openshell sandbox download "$SANDBOX" /sandbox/infrastructure "${WORKDIR_HOST}/${RUN_ID}" >/dev/null 2>&1 || true
openshell sandbox download "$SANDBOX" /sandbox/note.md "${WORKDIR_HOST}/${RUN_ID}-note.md" >/dev/null 2>&1 || true

PR_URL=""
if [ -d "${WORKDIR_HOST}/${RUN_ID}/infrastructure/.git" ]; then
  cd "${WORKDIR_HOST}/${RUN_ID}/infrastructure"
  git config user.name "homelab-agent"
  git config user.email "agent@thein3rovert.dev"
  git checkout -b "$BRANCH" >/dev/null 2>&1 || true
  git add -A
  if ! git diff --cached --quiet; then
    git commit -q -m "agent: ${RUN_ID} investigation" || die "commit failed" 3
    git push -q "https://x-access-token:${AGENT_GITHUB_TOKEN}@github.com/thein3rovert/infrastructure.git" \
      "HEAD:refs/heads/$BRANCH" || die "push failed (token scope?)" 3
    PR_URL="$(gh pr create --repo thein3rovert/infrastructure --head "$BRANCH" \
      --title "agent: ${RUN_ID}" --body "Automated investigation PR (HML-081). Review before merge; apply runs only from main." 2>/dev/null || true)"
    log "PR: ${PR_URL:-created (url unknown)}"
  else
    log "no changes proposed"
  fi
fi

# --- 6. one note per task (git notes repo; brain vault is Obsidian-Sync, not git)
NOTES_DIR="${WORKDIR_HOST}/notes"
[ -d "$NOTES_DIR/.git" ] || git clone -q "https://x-access-token:${AGENT_GITHUB_TOKEN}@github.com/${NOTES_REPO}.git" "$NOTES_DIR" \
  || die "notes clone failed" 3
NOTE="${NOTES_DIR}/agent/${RUN_ID}.md"
mkdir -p "$(dirname "$NOTE")"
{
  echo "# Agent run ${RUN_ID}"
  echo
  echo "- When: ${STAMP}"
  echo "- Sandbox: ${SANDBOX}"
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
  cat "${WORKDIR_HOST}/${RUN_ID}-note.md" 2>/dev/null || echo "(agent wrote no note)"
} > "$NOTE"
cd "$NOTES_DIR"
git add "agent/${RUN_ID}.md"
git -c user.name="homelab-agent" -c user.email="agent@thein3rovert.dev" \
  commit -q -m "agent: note ${RUN_ID}" || true
git push -q origin HEAD || die "notes push failed" 3

log "done rc=0 pr=${PR_URL:-none} note=agent/${RUN_ID}.md"
exit 0
