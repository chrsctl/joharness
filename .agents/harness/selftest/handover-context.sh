# handover-context.sh — one selftest topic, sourced by ../selftest.sh in the
# order that file lists.
#
# Not runnable alone and not meant to be: the runner defines the
# assertion helpers, the counters and the shared fixtures, and sourcing
# is inlining — a topic that builds state a later topic reads behaves
# exactly as it did when they shared one file.
#
# Reads $work, the shared scratch repo the runner builds before any topic
# is sourced (../selftest.sh, `work=`).
#
# SC2154 is off for that reason and only that reason: every name it would
# flag here is assigned in the runner or in an earlier topic, while this
# file is linted on its own. The cost is real — a typo in a variable name
# goes unflagged here — and is accepted per file, not repo-wide.
#
# The wording matters: a comment line STARTING with the linter's own name
# is read as a directive, and an earlier draft of this paragraph began one
# that way. Thirteen files failed to parse.
# shellcheck shell=bash disable=SC2154

# --- handover hook ----------------------------------------------------------
step "handover-context.sh"

out="$(CLAUDE_PROJECT_DIR="$work" HANDOVER_FETCH=1 \
  bash "${ROOT}/.agents/harness/handover-context.sh" 2>&1)"

expect "reports current branch" "Branch: feature" "$out"
refute "no longer prompts for a missing workstream file (the role says it)" \
  "No workstream file on this branch" "$out"
expect "lists rival branch's workstream file" "origin/rival: docs/handover/rival-ws.md" "$out"
expect "surfaces wanted agent tier" "wants opus" "$out"
expect "flags file overlap" "TOUCHES THE SAME FILES AS THIS BRANCH: shared.txt" "$out"
expect "gives the git show command" "git show origin/rival:docs/handover/rival-ws.md" "$out"
expect "flags workstream file rotting on main" "docs/handover/stale-ws.md" "$out"
expect "rot check ignores status field" "Merged = finished" "$out"
expect "rot check counts every file" "2 workstream file(s) left" "$out"
expect "rot check lists them under the cap" "  docs/handover/stale-ws-two.md" "$out"
expect "rot check points at step 7" "step 7 not happening" "$out"

# HANDOVER_SCOPE=branch: this branch's own files and nothing fleet-wide —
# the orchestrated session start, where nobody reads the other branches.
out3="$(CLAUDE_PROJECT_DIR="$work" HANDOVER_FETCH=0 HANDOVER_SCOPE=branch \
  bash "${ROOT}/.agents/harness/handover-context.sh" 2>&1)"
expect "branch scope reports the branch" "Branch: feature" "$out3"
refute "and does not prompt for a missing workstream file" \
  "No workstream file on this branch" "$out3"
refute "but walks no other branch" "origin/rival" "$out3"
refute "flags no overlap" "TOUCHES THE SAME FILES" "$out3"
refute "and runs no rot check" "workstream file(s) left" "$out3"

# The listing is bounded: 23 files was 23 lines of context in every session,
# and a wall of paths reads as somebody else's chore. Count is the signal.
out2="$(CLAUDE_PROJECT_DIR="$work" HANDOVER_FETCH=0 JOHARNESS_STALE_SHOWN=1 \
  bash "${ROOT}/.agents/harness/handover-context.sh" 2>&1)"
expect "capped listing still counts every file" "2 workstream file(s) left" "$out2"
refute "capped listing stops at the cap" "  docs/handover/stale-ws.md" "$out2"
expect "capped listing names the tail" "... and 1 more" "$out2"

# A non-ASCII workstream name on another branch (issue 1047).
hqwork="${TMP}/hqwork"
git init -q --bare "${TMP}/hqorigin.git"
git init -q "$hqwork"
git -C "$hqwork" symbolic-ref HEAD refs/heads/main
printf 'code\n' >"${hqwork}/code.txt"
commit_all "$hqwork" "base"
git -C "$hqwork" remote add origin "${TMP}/hqorigin.git"
git -C "$hqwork" push -qu origin main
git -C "$hqwork" checkout -qb hqrival
mkdir -p "${hqwork}/docs/handover"
printf -- '---\nworkstream: cafe\nstatus: in-progress\nagent: opus\n---\n' \
  >"${hqwork}/docs/handover/café.md"
printf -- '---\nworkstream: bidi\nstatus: in-progress\n---\n' \
  >"${hqwork}/docs/handover/a"$'\342\200\256'"b.md"
commit_all "$hqwork" "rival workstream"
git -C "$hqwork" push -qu origin hqrival
git -C "$hqwork" checkout -q main
out="$(CLAUDE_PROJECT_DIR="$hqwork" HANDOVER_FETCH=0 \
  bash "${ROOT}/.agents/harness/handover-context.sh" 2>&1)"
expect "lists a non-ASCII workstream name" "origin/hqrival: docs/handover/café.md" "$out"
expect "a bidi override in a name shows as ?" "docs/handover/a?b.md" "$out"
refute "and its bytes never print" $'\342\200\256' "$out"
