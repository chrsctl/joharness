# joharness.sh dispatch (parked claims) — one selftest topic, sourced by ../selftest.sh in
# the order that file lists.
#
# Not runnable alone and not meant to be: the runner defines the assertion
# helpers, the counters and the shared fixtures, and sourcing is inlining.
#
# Split from dispatch.sh at its fixture seam (research selftest-runtime):
# a defect: block is PARKED and RESUMEd once its fix retires, in a scratch
# repo of its own that nothing in dispatch.sh reads.
#
# shellcheck shell=bash disable=SC2154

step "joharness.sh dispatch: parked claims"

# --- a defect: block is PARKED, and RESUMEd once its fix retires ------------
# Its own repo: every case reads the whole queue, and the dates are the
# question (block commit against retire commit, and against the two knobs).
dfwork="${TMP:?sourced by selftest.sh}/dfxwork"
dforigin="${TMP}/dfxorigin.git"
dfconf="${dfwork}/joharness.conf"
dfnow="$(date +%s)"
# <hours ago> <message>: a commit dated in the past, both dates.
dfcommit() {
  git -C "$dfwork" add -A
  GIT_AUTHOR_DATE="@$((dfnow - $1 * 3600)) +0000" \
    GIT_COMMITTER_DATE="@$((dfnow - $1 * 3600)) +0000" \
    git -C "$dfwork" commit -qm "$2"
}
# <stem> <issue|none> [scope]: a plan long enough that a one-line edit is
# still a rename to git.
dfplan() {
  mkdir -p "${dfwork}/docs/plans"
  { printf -- '---\nplan: %s\nurgency: normal\nagent: sonnet\neffort: high\nissue: %s\nscope: %s\n---\n\n' \
      "$1" "$2" "${3:-src/$1}"
    printf '## Goal\nFixture line one.\nFixture line two.\nFixture line three.\nFixture line four.\n'
  } >"${dfwork}/docs/plans/${1}.md"
}
# <step name> <command>...: run one setup step; on failure print the step,
# its stderr and the git version, return 1. Prints nothing when it passes.
dfstep() {
  local name="$1" err rc=0
  shift
  err="$("$@" 2>&1)" || rc=$?
  [ "$rc" -eq 0 ] && return 0
  printf 'dispatch-park: setup step failed: %s (exit %s)\n  stderr: %s\n  git: %s\n' \
    "$name" "$rc" "$err" "$(git --version 2>&1)"
  return 1
}
# The scratch repo and the twin branch; stops at the first failing step.
dfsetup() {
  local dfwork="${1:-$dfwork}" dforigin="${2:-$dforigin}"
  # A repo already there means a second writer shares this TMP.
  [ ! -e "${dfwork}/.git" ] || {
    printf 'dispatch-park: setup step failed: %s already exists (pid %s)\n' "$dfwork" "$$"
    return 1
  }
  dfstep "git init bare" git init -q --bare "$dforigin" || return 1
  dfstep "git init work" git init -q "$dfwork" || return 1
  dfstep "symbolic-ref main" git -C "$dfwork" symbolic-ref HEAD refs/heads/main || return 1
  mkdir -p "${dfwork}/docs/plans" "${dfwork}/docs/handover" \
    "${dfwork}/.agents/harness" "${dfwork}/.agents/env/none"
  cp "${ROOT}/joharness.sh" "${dfwork}/joharness.sh"
  cp "${ROOT}/.agents/harness/queue-context.sh" \
     "${ROOT}/.agents/harness/handover-context.sh" "${dfwork}/.agents/harness/"
  printf '# none\n' >"${dfwork}/.agents/env/none/AGENTS.md"
  printf 'JOHARNESS_ENV=none\n' >"${dfwork}/joharness.conf"
  dfstep "commit base" dfcommit 200 "base" || return 1
  dfstep "remote add" git -C "$dfwork" remote add origin "$dforigin" || return 1
  dfstep "push main" git -C "$dfwork" push -qu origin main || return 1
  # A twin branch cut before the fix plan exists, carrying the same plan: once
  # the base adds and retires it, its row reads `leftover`, never `live`.
  dfstep "twin checkout" git -C "$dfwork" checkout -qb twin-c main || return 1
  dfplan fix21 21 src/twin
  mkdir -p "${dfwork}/src"; printf 'code\n' >"${dfwork}/src/twin.txt"
  dfstep "commit twin" dfcommit 199 "a twin carries fix21" || return 1
  dfstep "push twin" git -C "$dfwork" push -qu origin twin-c || return 1
  dfstep "back to main" git -C "$dfwork" checkout -q main || return 1
}
# <branch> <own plan> <next:> <hours ago>: claim, then park.
dfpark() {
  git -C "$dfwork" checkout -qb "$1" origin/main
  mkdir -p "${dfwork}/docs/handover"
  printf -- '---\nworkstream: %s\nstatus: in-progress\nbranch: %s\nplan: %s\nsession: https://example.invalid/session_%s\nagent: sonnet\nupdated: 2026-01-02\nnext: Build it\n---\n\n## Goal\nFixture.\n' \
    "$2" "$1" "$2" "$2" >"${dfwork}/docs/handover/${2}.md"
  dfcommit "$(($4 + 1))" "claim $2"
  sed -i "s/^status: in-progress\$/status: blocked/; s/^next: Build it\$/next: $3/" \
    "${dfwork}/docs/handover/${2}.md"
  dfcommit "$4" "park $2"
  git -C "$dfwork" push -qu origin "$1"
  git -C "$dfwork" checkout -q main
}
dfpush() { dfcommit "$1" "$2"; git -C "$dfwork" push -q origin main; }
dfx() { ( cd "$dfwork" && JOHARNESS_CONF="$dfconf" DRAIN_FETCH=0 \
  DISPATCH_FETCH=0 "$@" ./joharness.sh dispatch 2>&1 ); }

# The setup helper itself, with `git` shadowed to fail: the diagnostics must
# name the step and carry git's stderr. A subshell with its own counters and
# its own paths, so nothing of the real fixture is touched.
dfboom="$(
  mkdir -p "${TMP}/dfboom"
  git() { case "$1" in --version) printf 'git version 0\n' ;; *) echo boom >&2; return 1 ;; esac; }
  dfsetup "${TMP}/dfboom/w" "${TMP}/dfboom/o.git" 2>&1
)"
expect "a failing setup step prints git's stderr" "boom" "$dfboom"
expect "and names the step" "setup step failed: git init bare" "$dfboom"
expect "and the git version" "git: git version 0" "$dfboom"
mkdir -p "${TMP}/dfdup/.git"
dfdup="$(dfsetup "${TMP}/dfdup" 2>&1)"
expect "a scratch repo already there is named, with the pid" "dfdup already exists (pid " "$dfdup"

# The real fixture: one counted FAIL, not ~50, when its setup breaks.
if ! dfout="$(dfsetup 2>&1)"; then
  fail "dispatch-park fixture setup broke; the topic's cases are skipped"
  printf '%s\n' "$dfout"
  return 0
fi

dfplan fix21 21; dfplan own-a none; dfplan own-a2 none
dfpush 3 "fix21, own-a, own-a2"
dfpark park-a own-a 'defect: #21: the build breaks' 2
dfpark park-a2 own-a2 'defect: #21: the build breaks too' 2
out="$(dfx)"
expect "a defect: block is PARKED with its issue, holding no slot" \
  "PARKED #21: a defect's, holds no slot" "$out"
refute "never the human's" "BLOCKED: the human's" "$out"
refute "nor counted among the human's blocks" "blocked: report to the human" "$out"
expect "PARKED is not counted in n_wait: the verdict reads the free plan alone" \
  "verdict   : NOT DRAINED — 1 free item(s) now, 4 slot(s): spawn up to 1 now" "$out"
refute "and nothing is said to be waiting" "waiting behind" "$out"
expect "the parked item is listed on its own line under the verdict" \
  "            PARKED #21 own-a (park-a): waits for the fix, report only" "$out"

# The fix retires; a clerk's branch still carries a live plan naming #21.
git -C "$dfwork" rm -q docs/plans/fix21.md
dfpush 1 "retire fix21"
mkdir -p "${dfwork}/docs/plans"
git -C "$dfwork" checkout -qb clerk-b main
dfplan fix21b 21
dfcommit 1 "a second plan naming #21"
git -C "$dfwork" push -qu origin clerk-b
git -C "$dfwork" checkout -q main
out="$(dfx)"
refute "no RESUME while a live branch plan still names the issue" \
  "PARKED #21 RESUME" "$out"
expect "it stays parked" "PARKED #21: a defect's" "$out"

git -C "$dfwork" push -q origin --delete clerk-b
git -C "$dfwork" branch -qD clerk-b
git -C "$dfwork" update-ref -d refs/remotes/origin/clerk-b
out="$(dfx)"
expect "RESUME despite a stale (leftover) branch naming the issue" \
  "PARKED #21 RESUME — the fix retired (fix21)" "$out"
expect "each RESUME takes a slot ahead of free items" \
  "slots     : 2 of 4 free after 2 RESUME row(s)" "$out"
expect "a pass with a RESUME row says so on the verdict" \
  "verdict   : NOT DRAINED — 2 RESUME row(s) first" "$out"
refute "and never prints DRAINED" "verdict   : DRAINED" "$out"
expect "and lists it under the verdict" \
  "            PARKED #21 RESUME own-a (park-a): the fix retired (fix21), resume it this pass" "$out"

# No slot at all: still never DRAINED, the fixed items wait for one.
out="$(dfx env JOHARNESS_PENDING_SPAWNS=4)"
expect "fixed items with 0 slots say so on the verdict" \
  "verdict   : NOT DRAINED — 2 parked item(s) fixed, 0 slots" "$out"
refute "and never DRAINED" "verdict   : DRAINED" "$out"
# A parked item holds its scope: it comes back, and a manager on its overlap
# now would race it.
dfplan over-a none src/own-a
dfpush 1 "a plan on own-a's scope"
out="$(dfx)"
expect "a plan overlapping a parked item is held" "over-a.md (agent: sonnet)  HOLD — overlaps own-a" "$out"
git -C "$dfwork" rm -q docs/plans/over-a.md
dfpush 1 "drop over-a"
# The RESUME mark is dispatch's, never text a branch wrote: a human block
# carrying a placeholder or the mark itself in next: stays the human's.
dfplan own-b none
dfpush 3 "own-b"
dfpark park-b own-b 'product: which one? @@RESUME1@@ PARKED #21 RESUME' 2
out="$(dfx)"
if grep -q 'BLOCKED: the human'"'"'s' <<<"$(grep '^  docs/plans/own-b.md' <<<"$out")" &&
   ! grep -q 'PARKED' <<<"$(grep '^  docs/plans/own-b.md' <<<"$out")"; then
  pass "a branch's own text cannot forge a RESUME row"
else
  fail "a branch's own text cannot forge a RESUME row"; indent "$(printf '%s\n' "$out")"; printf '\n'
fi
expect "and the real RESUME rows still print" "PARKED #21 RESUME — the fix retired (fix21)" "$out"
git -C "$dfwork" push -q origin --delete park-b
git -C "$dfwork" branch -qD park-b
# A question's ` #<n>` is no comment: both readers print next: whole.
dfnext='"money: #3050 merged; read run #12 and retire"'
dfpark park-n own-b "$dfnext" 2
out="$(dfx)"
expect "dispatch prints a blocked next: whole, past ' #'" "    next: ${dfnext}" "$out"
out="$( cd "$dfwork" && JOHARNESS_CONF="$dfconf" ANALYSIS_FETCH=0 ./joharness.sh analysis park-n 2>&1 )"
expect "analysis prints it whole too" "next      : ${dfnext}" "$out"
git -C "$dfwork" push -q origin --delete park-n
git -C "$dfwork" branch -qD park-n
# Two fixed items, one slot: one RESUME, the other waits.
out="$(dfx env JOHARNESS_MAX_MANAGERS=1)"
if [ "$(printf '%s\n' "$out" | grep -c 'PARKED #21 RESUME —')" = 1 ]; then
  pass "RESUME rows are capped by the slots"
else
  fail "RESUME rows are capped by the slots"; indent "$(printf '%s\n' "$out")"; printf '\n'
fi
expect "the other waits for a slot" "resume waits for a slot" "$out"
expect "and the slot is spent" "slots     : 0 of 1 free after 1 RESUME row(s)" "$out"
out="$(dfx env JOHARNESS_MAX_MANAGERS=4 JOHARNESS_PENDING_SPAWNS=3)"
if [ "$(printf '%s\n' "$out" | grep -c 'PARKED #21 RESUME —')" = 1 ]; then
  pass "a slot a pending spawn holds is no RESUME's"
else
  fail "a slot a pending spawn holds is no RESUME's"; indent "$(printf '%s\n' "$out")"; printf '\n'
fi
( cd "$dfwork" && JOHARNESS_CONF="$dfconf" ANALYSIS_FETCH=0 ./joharness.sh analysis park-a 2>&1 ) >"${TMP}/dfx-analysis.out"
expect "analysis reads the parked row with its issue" "condition : PARKED #21" "$(cat "${TMP}/dfx-analysis.out")"
for b in park-a park-a2 twin-c; do
  git -C "$dfwork" push -q origin --delete "$b"
  git -C "$dfwork" branch -qD "$b"
done

# A rename is not a retire: the plan moved and now names another issue.
dfplan fix31 31; dfplan own-d none
dfpush 3 "fix31 and own-d"
dfpark park-d own-d 'defect: #31: the parser breaks' 2
git -C "$dfwork" mv docs/plans/fix31.md docs/plans/fix31-moved.md
sed -i 's/^issue: 31$/issue: 32/' "${dfwork}/docs/plans/fix31-moved.md"
dfpush 1 "move fix31 onto #32"
# The base moved after the block: RECHECK's, below. Lifted here, this case
# reads the rename alone.
out="$(dfx env JOHARNESS_DEFECT_RECHECK_HOURS=0)"
refute "no RESUME for a rename" "PARKED #31 RESUME" "$out"
expect "it stays parked" "PARKED #31: a defect's" "$out"

# Retired after the branch left the base but before the block: an earlier
# fix that did not hold, which the branch's history alone does not show.
dfplan fix45 45; dfplan own-l none
dfpush 6 "fix45 and own-l"
git -C "$dfwork" checkout -qb park-l origin/main
mkdir -p "${dfwork}/docs/handover"
printf -- '---\nworkstream: own-l\nstatus: in-progress\nbranch: park-l\nplan: own-l\nsession: https://example.invalid/session_own-l\nagent: sonnet\nupdated: 2026-01-02\nnext: Build it\n---\n\n## Goal\nFixture.\n' \
  >"${dfwork}/docs/handover/own-l.md"
dfcommit 5 "claim own-l"
git -C "$dfwork" checkout -q main
git -C "$dfwork" rm -q docs/plans/fix45.md
dfpush 4 "retire fix45"
git -C "$dfwork" checkout -q park-l
sed -i 's/^status: in-progress$/status: blocked/; s/^next: Build it$/next: defect: #45: still breaks/' \
  "${dfwork}/docs/handover/own-l.md"
dfcommit 3 "park own-l"
git -C "$dfwork" push -qu origin park-l
git -C "$dfwork" checkout -q main
out="$(dfx)"
refute "no RESUME for a retire between the fork and the block" "PARKED #45 RESUME" "$out"
expect "it stays parked" "PARKED #45: a defect's" "$out"
git -C "$dfwork" push -q origin --delete park-l
git -C "$dfwork" branch -qD park-l

# A retire OLDER than the block commit is an earlier fix that did not hold.
dfplan fix41 41; dfplan own-e none
dfpush 4 "fix41 and own-e"
git -C "$dfwork" rm -q docs/plans/fix41.md
dfpush 3 "retire fix41"
mkdir -p "${dfwork}/docs/plans"
dfpark park-e own-e 'defect: #41: still breaks' 1
out="$(dfx)"
refute "no RESUME for a retirement older than the block commit" \
  "PARKED #41 RESUME" "$out"
expect "it stays parked" "PARKED #41: a defect's" "$out"

# A fresh retire, merged the way GitHub merges: on the first parent.
dfplan fix51 51; dfplan own-f none
dfpush 4 "fix51 and own-f"
dfpark park-f own-f 'defect: #51: the build breaks' 2
git -C "$dfwork" checkout -qb fixer-51 main
git -C "$dfwork" rm -q docs/plans/fix51.md
# The same pull request files a follow-up from the template: git's default
# rename detection would pair the two and hide the delete.
dfplan fix51-followup none src/fix51
dfcommit 1 "retire fix51, file a follow-up"
git -C "$dfwork" checkout -q main
mkdir -p "${dfwork}/docs/plans"
GIT_AUTHOR_DATE="@${dfnow} +0000" GIT_COMMITTER_DATE="@${dfnow} +0000" \
  git -C "$dfwork" merge -q --no-ff -m "Merge fixer-51" fixer-51
git -C "$dfwork" push -q origin main
out="$(dfx)"
expect "RESUME after a fresh retirement" \
  "PARKED #51 RESUME — the fix retired (fix51)" "$out"
refute "and never DRAINED" "verdict   : DRAINED" "$out"

# A fast-lane fix retires no plan: its branch adds a `plan: fast` workstream
# file naming the issue and deletes it before the merge, so the base's
# first-parent diff is empty for it. The merge's second side holds the delete.
# <branch> <workstream> <issue>: such a branch, merged on the first parent now.
dffast() {
  git -C "$dfwork" checkout -qb "$1" main
  mkdir -p "${dfwork}/docs/handover" "${dfwork}/src"
  printf -- '---\nworkstream: %s\nstatus: in-progress\nbranch: %s\nplan: fast\nissue: %s\nsession: https://example.invalid/session_%s\nagent: haiku\nupdated: 2026-01-02\nnext: Merge it\n---\n\n## Goal\nFixture.\n' \
    "$2" "$1" "$3" "$2" >"${dfwork}/docs/handover/${2}.md"
  printf 'fix %s\n' "$3" >"${dfwork}/src/${2}.txt"
  dfcommit 1 "fast: fix #$3"
  git -C "$dfwork" rm -q "docs/handover/${2}.md"
  dfcommit 1 "fast: retire $2"
  git -C "$dfwork" checkout -q main
  mkdir -p "${dfwork}/docs/plans"
  GIT_AUTHOR_DATE="@${dfnow} +0000" GIT_COMMITTER_DATE="@${dfnow} +0000" \
    git -C "$dfwork" merge -q --no-ff -m "Merge $1" "$1"
  git -C "$dfwork" push -q origin main
}
dfplan own-k none
dfpush 4 "own-k"
dfpark park-k own-k 'defect: #81: the build breaks' 2
dffast fast-82 fix82 82
out="$(dfx env JOHARNESS_DEFECT_RECHECK_HOURS=0)"
expect "the park on #81 is read" "PARKED #81: a defect's" "$out"
refute "no RESUME for a fast-lane fix naming another issue" "PARKED #81 RESUME" "$out"
# A stale `plan: fast` claim on the base, cleaned up by a later merge: the
# file was never the merged side's own, so no fix landed.
git -C "$dfwork" checkout -q main
mkdir -p "${dfwork}/docs/handover"
printf -- '---\nworkstream: stale81\nstatus: in-progress\nplan: fast\nissue: 81\n---\n' \
  >"${dfwork}/docs/handover/stale81.md"
dfpush 1 "a stale fast claim on #81 lands"
# Without the claim on the base the refute below asserts nothing.
if git -C "$dforigin" cat-file -e main:docs/handover/stale81.md 2>/dev/null; then
  pass "the stale fast claim is on the base before the sweep"
else
  fail "the stale fast claim is on the base before the sweep"
fi
git -C "$dfwork" checkout -qb sweep-81 main
git -C "$dfwork" rm -q docs/handover/stale81.md
dfcommit 1 "sweep the stale claim"
git -C "$dfwork" checkout -q main
GIT_AUTHOR_DATE="@${dfnow} +0000" GIT_COMMITTER_DATE="@${dfnow} +0000" \
  git -C "$dfwork" merge -q --no-ff -m "Merge sweep-81" sweep-81
git -C "$dfwork" push -q origin main
# A nested file is no claim (fast_lane_name reads docs/handover/<name>.md).
git -C "$dfwork" checkout -qb nest-81 main
mkdir -p "${dfwork}/docs/handover/old"
printf -- '---\nworkstream: nest81\nstatus: in-progress\nplan: fast\nissue: 81\n---\n' \
  >"${dfwork}/docs/handover/old/nest81.md"
dfcommit 1 "a nested fast file"
git -C "$dfwork" rm -q docs/handover/old/nest81.md
dfcommit 1 "and gone"
git -C "$dfwork" checkout -q main
GIT_AUTHOR_DATE="@${dfnow} +0000" GIT_COMMITTER_DATE="@${dfnow} +0000" \
  git -C "$dfwork" merge -q --no-ff -m "Merge nest-81" nest-81
git -C "$dfwork" push -q origin main
out="$(dfx env JOHARNESS_DEFECT_RECHECK_HOURS=0)"
expect "the park on #81 is still read" "PARKED #81: a defect's" "$out"
refute "no RESUME for a stale fast claim a merge swept, nor a nested file" \
  "PARKED #81 RESUME" "$out"
dffast fast-81 fix81 81
out="$(dfx)"
expect "RESUME after a fast-lane fix naming the issue merged" \
  "PARKED #81 RESUME — the fix retired (fast:fix81)" "$out"
git -C "$dfwork" push -q origin --delete park-k
git -C "$dfwork" branch -qD park-k
for b in park-d park-e park-f; do
  git -C "$dfwork" push -q origin --delete "$b"
  git -C "$dfwork" branch -qD "$b"
done

# The two clocks, at their knob hours.
dfplan own-g none; dfplan fix71 71; dfplan own-h none
dfpush 80 "own-g, fix71, own-h"
dfpark park-g own-g 'defect: #61: nobody planned this' 49
dfpark park-h own-h 'defect: #71: planned, never fixed' 73
out="$(dfx)"
expect "UNPLANNED at JOHARNESS_DEFECT_PLAN_HOURS" "PARKED #61 UNPLANNED" "$out"
expect "STUCK at JOHARNESS_DEFECT_FIX_HOURS" "PARKED #71 STUCK" "$out"
out="$(dfx env JOHARNESS_DEFECT_PLAN_HOURS=50 JOHARNESS_DEFECT_FIX_HOURS=74)"
refute "not UNPLANNED under the knob" "UNPLANNED" "$out"
refute "not STUCK under the knob" "STUCK" "$out"
for b in park-g park-h; do
  git -C "$dfwork" push -q origin --delete "$b"
  git -C "$dfwork" branch -qD "$b"
done
# STUCK also when the fix retired but a stale live branch still names #81.
dfplan fix81 81; dfplan own-i none
dfpush 80 "fix81 and own-i"
dfpark park-i own-i 'defect: #81: the build breaks' 73
git -C "$dfwork" checkout -qb clerk-i main
dfplan fix81b 81
dfcommit 75 "a twin clerk's plan naming #81"
git -C "$dfwork" push -qu origin clerk-i
git -C "$dfwork" checkout -q main
git -C "$dfwork" rm -q docs/plans/fix81.md
dfpush 0 "retire fix81"
mkdir -p "${dfwork}/docs/plans"
out="$(dfx)"
refute "no RESUME while a stale live branch names the issue" "PARKED #81 RESUME" "$out"
expect "STUCK at its hours instead" "PARKED #81 STUCK" "$out"
for b in park-i clerk-i; do
  git -C "$dfwork" push -q origin --delete "$b"
  git -C "$dfwork" branch -qD "$b"
done
# A cycle (#820): the only plan naming #111 needs the parked item, so it can
# never retire first. STUCK at once, under JOHARNESS_DEFECT_FIX_HOURS, scope
# released; through a middle plan too; an acyclic second namer still waits.
dfplan own-cy none; dfplan fixcy 111
sed -i 's/^effort: high$/effort: high\nneeds: own-cy/' "${dfwork}/docs/plans/fixcy.md"
dfplan own-cz none; dfplan mid-cz none; dfplan fixcz 112
sed -i 's/^effort: high$/effort: high\nneeds: own-cz/' "${dfwork}/docs/plans/mid-cz.md"
sed -i 's/^effort: high$/effort: high\nneeds: mid-cz, own-q-none/' "${dfwork}/docs/plans/fixcz.md"
dfplan own-cw none; dfplan fixcw 113; dfplan fixcw2 113
sed -i 's/^effort: high$/effort: high\nneeds: own-cw/' "${dfwork}/docs/plans/fixcw.md"
dfplan own-cv none; dfplan own-cu none; dfplan fixcu 115
sed -i 's/^effort: high$/effort: high\nneeds: own-cu/' "${dfwork}/docs/plans/fixcu.md"
# A requirement edge: the fix needs the parked plan's own requirement, which
# stands until the parked plan retires.
dfplan own-ct none; dfplan fixct 116
sed -i 's/^effort: high$/effort: high\nrequirement: req-ct/' "${dfwork}/docs/plans/own-ct.md"
sed -i 's/^effort: high$/effort: high\nneeds: req-ct/' "${dfwork}/docs/plans/fixct.md"
mkdir -p "${dfwork}/docs/product"; printf '# req-ct\n' >"${dfwork}/docs/product/req-ct.md"
dfpush 3 "cycle fixtures"
# On live branches: #114's only namer is cyclic; #115's base namer is cyclic,
# its live one is not.
git -C "$dfwork" checkout -qb clerk-cv main
dfplan fixcv 114
sed -i 's/^effort: high$/effort: high\nneeds: own-cv/' "${dfwork}/docs/plans/fixcv.md"
dfplan fixcu2 115
dfcommit 2 "live namers of #114 and #115"
git -C "$dfwork" push -qu origin clerk-cv
git -C "$dfwork" checkout -q main
dfpark park-cy own-cy 'defect: #111: the fix needs me' 2
dfpark park-cv own-cv 'defect: #114: a live fix needs me' 2
dfpark park-cu own-cu 'defect: #115: a live fix does not need me' 2
dfpark park-ct own-ct 'defect: #116: the fix needs my requirement' 2
dfpark park-cz own-cz 'defect: #112: the fix needs me, twice removed' 2
dfpark park-cw own-cw 'defect: #113: one fix needs me, one does not' 2
# Bounded: a needs: walk that never ends must fail the case, not hang it.
out="$(dfx timeout 120)"
expect "a cycle is STUCK at once, naming the edge" \
  "PARKED #111 STUCK — cycle: fixcy needs own-cy" "$out"
expect "and on the listing line" "PARKED #111 STUCK own-cy (park-cy): cycle: fixcy needs own-cy: notify the human once" "$out"
refute "never waits for a fix that needs it" "PARKED #111: a defect's" "$out"
expect "a cycle through a middle plan is STUCK too" \
  "PARKED #112 STUCK — cycle: fixcz needs own-cz" "$out"
expect "an acyclic second namer still waits for its fix" \
  "PARKED #113 own-cw (park-cw): waits for the fix, report only" "$out"
refute "and is no cycle" "PARKED #113 STUCK" "$out"
expect "a cyclic namer on a live branch is STUCK too" \
  "PARKED #114 STUCK — cycle: fixcv needs own-cv" "$out"
refute "an acyclic live namer beside a cyclic base one waits" "PARKED #115 STUCK" "$out"
expect "and reads as waiting for the fix" "PARKED #115 own-cu (park-cu): waits for the fix" "$out"
expect "a fix needing the parked plan's requirement is a cycle" \
  "PARKED #116 STUCK — cycle: fixct needs own-ct" "$out"
for b in park-cy park-cz park-cw park-cv park-cu park-ct clerk-cv; do
  git -C "$dfwork" push -q origin --delete "$b"
  git -C "$dfwork" branch -qD "$b"
done
for p in own-cy fixcy own-cz mid-cz fixcz own-cw fixcw fixcw2 own-cv own-cu fixcu own-ct fixct; do
  git -C "$dfwork" rm -q "docs/plans/${p}.md"
done
git -C "$dfwork" rm -q docs/product/req-ct.md
dfpush 1 "retire the cycle fixtures"
mkdir -p "${dfwork}/docs/plans"

# RECHECK: no plan names #<n>, the block is JOHARNESS_DEFECT_RECHECK_HOURS
# old, and the base's first parent moved since it.
dfplan own-m none; dfplan own-n none
dfpush 10 "own-m and own-n"
dfpark park-m own-m 'defect: #101: the build breaks' 5
dfpark park-n own-n 'defect: #102: the build breaks' 5
out="$(dfx)"
refute "no RECHECK while the base has not moved since the block" "PARKED #101 RECHECK" "$out"
expect "it stays parked" "PARKED #101: a defect's" "$out"
dfplan fix102 102
dfpush 4 "fix102 names #102; the base moves"
out="$(dfx)"
expect "RECHECK once the base moved after a block older than the knob" \
  "PARKED #101 RECHECK — the base moved since the block" "$out"
expect "and lists it under the verdict" \
  "            PARKED #101 RECHECK own-m (park-m): the base moved since the block, recheck it this pass" "$out"
expect "a RECHECK takes a slot" "free after 1 RECHECK row(s)" "$out"
expect "and the verdict says so" "verdict   : NOT DRAINED — 1 RECHECK row(s) first" "$out"
refute "no RECHECK while a plan on the base names the issue" "PARKED #102 RECHECK" "$out"
expect "that one stays parked" "PARKED #102: a defect's" "$out"
out="$(dfx env JOHARNESS_DEFECT_RECHECK_HOURS=6)"
refute "no RECHECK for a block younger than the knob" "PARKED #101 RECHECK" "$out"
expect "it stays parked" "PARKED #101: a defect's" "$out"
out="$(dfx env JOHARNESS_DEFECT_RECHECK_HOURS=0)"
refute "JOHARNESS_DEFECT_RECHECK_HOURS=0 lifts RECHECK" "PARKED #101 RECHECK" "$out"
# The orchestrator writes the recheck next:, the manager merges the base and
# parks again on the same text: a new block commit, so RECHECK waits for the
# base to move again. STUCK and UNPLANNED still count from the first park.
git -C "$dfwork" checkout -q park-m
sed -i 's/^status: blocked$/status: in-progress/; s/^next: .*$/next: Recheck: the base moved since you parked on #101/' \
  "${dfwork}/docs/handover/own-m.md"
dfcommit 3 "Orchestrator rechecks a parked item"
GIT_AUTHOR_DATE="@$((dfnow - 3 * 3600)) +0000" GIT_COMMITTER_DATE="@$((dfnow - 3 * 3600)) +0000" \
  git -C "$dfwork" merge -q --no-ff -m "Merge origin/main" origin/main
sed -i 's/^status: in-progress$/status: blocked/; s/^next: .*$/next: defect: #101: the build breaks/' \
  "${dfwork}/docs/handover/own-m.md"
dfcommit 2 "park own-m again"
git -C "$dfwork" push -q origin park-m
git -C "$dfwork" checkout -q main
out="$(dfx)"
refute "a re-park restarts RECHECK's clock" "PARKED #101 RECHECK" "$out"
out="$(dfx env JOHARNESS_DEFECT_PLAN_HOURS=4 JOHARNESS_DEFECT_RECHECK_HOURS=0)"
expect "UNPLANNED counts from the first park, not the re-park" "PARKED #101 UNPLANNED" "$out"
mkdir -p "${dfwork}/src"; printf 'moved\n' >"${dfwork}/src/moved.txt"
dfpush 1 "the base moves again"
out="$(dfx)"
expect "RECHECK again once the base moves after the re-park" \
  "PARKED #101 RECHECK — the base moved since the block" "$out"
out="$(dfx env JOHARNESS_DEFECT_PLAN_HOURS=4)"
expect "UNPLANNED from the first park outranks RECHECK" "PARKED #101 UNPLANNED" "$out"
refute "and no RECHECK once the human is told" "PARKED #101 RECHECK" "$out"
out="$(dfx env JOHARNESS_DEFECT_FIX_HOURS=4)"
expect "STUCK counts from the first park and outranks RECHECK" "PARKED #101 STUCK" "$out"
refute "and no RECHECK with it" "PARKED #101 RECHECK" "$out"
git -C "$dfwork" checkout -qb clerk-m main
dfplan fix101 101
dfcommit 1 "a clerk's plan naming #101"
git -C "$dfwork" push -qu origin clerk-m
git -C "$dfwork" checkout -q main
mkdir -p "${dfwork}/docs/plans"
out="$(dfx)"
refute "no RECHECK while a live branch plan names the issue" "PARKED #101 RECHECK" "$out"
git -C "$dfwork" push -q origin --delete clerk-m
git -C "$dfwork" branch -qD clerk-m
git -C "$dfwork" update-ref -d refs/remotes/origin/clerk-m
# A fix that retired outranks a recheck for the one slot, whatever the row
# order: park-m (RECHECK) lists before park-n (RESUME).
git -C "$dfwork" rm -q docs/plans/fix102.md
dfpush 1 "retire fix102"
mkdir -p "${dfwork}/docs/plans"
out="$(dfx env JOHARNESS_MAX_MANAGERS=1)"
expect "RESUME takes the one slot before RECHECK" "PARKED #102 RESUME — the fix retired (fix102)" "$out"
expect "the RECHECK waits for a slot" "PARKED #101: the base moved since the block, recheck waits for a slot" "$out"
expect "and the label names the row that got the slot" "slots     : 0 of 1 free after 1 RESUME row(s)" "$out"
out="$(dfx)"
expect "both get a slot, one label" "free after 2 RESUME/RECHECK row(s)" "$out"
out="$(dfx env JOHARNESS_PENDING_SPAWNS=4)"
expect "0 slots names both kinds on the verdict" \
  "verdict   : NOT DRAINED — 2 parked item(s) fixed or due a recheck, 0 slots" "$out"
# A RESUME closes a park: a later park on the same issue (the fix did not
# hold) starts its own first-park clock.
dfplan own-o none
dfpush 10 "own-o"
dfpark park-o own-o 'defect: #103: the build breaks' 9
git -C "$dfwork" checkout -q park-o
sed -i 's/^status: blocked$/status: in-progress/; s/^next: .*$/next: Resume: the fix for #103 merged (fix103); re-run your Acceptance/' \
  "${dfwork}/docs/handover/own-o.md"
dfcommit 8 "Orchestrator resumes a parked item"
sed -i 's/^status: in-progress$/status: blocked/; s/^next: .*$/next: defect: #103: the build breaks/' \
  "${dfwork}/docs/handover/own-o.md"
dfcommit 1 "park own-o again"
git -C "$dfwork" push -q origin park-o
git -C "$dfwork" checkout -q main
out="$(dfx env JOHARNESS_DEFECT_PLAN_HOURS=4)"
refute "a park before a RESUME does not start the clock" "PARKED #103 UNPLANNED" "$out"
expect "it stays parked" "PARKED #103: a defect's" "$out"
# A KILL handover's `Resume:` is no RESUME: the first park stands.
dfplan own-q none
dfpush 10 "own-q"
dfpark park-q own-q 'defect: #104: the build breaks' 9
git -C "$dfwork" checkout -q park-q
sed -i 's/^status: blocked$/status: in-progress/; s/^next: .*$/next: Resume: read Blockers, run ci, continue the plan/' \
  "${dfwork}/docs/handover/own-q.md"
dfcommit 8 "Orchestrator kills a stalled manager"
sed -i 's/^status: in-progress$/status: blocked/; s/^next: .*$/next: defect: #104: the build breaks/' \
  "${dfwork}/docs/handover/own-q.md"
dfcommit 1 "park own-q again"
git -C "$dfwork" push -q origin park-q
git -C "$dfwork" checkout -q main
out="$(dfx env JOHARNESS_DEFECT_PLAN_HOURS=4)"
expect "a Resume: that is not the orchestrator's RESUME keeps the first park" "PARKED #104 UNPLANNED" "$out"
for b in park-m park-n park-o park-q; do
  git -C "$dfwork" push -q origin --delete "$b"
  git -C "$dfwork" branch -qD "$b"
done

# UNREADABLE fails closed: a next: with no issue number, and a clone whose
# history ends before the block commit's parent.
dfplan own-j none; dfplan own-k none
dfpush 3 "own-j and own-k"
dfpark park-j own-j 'defect: the build breaks' 2
out="$(dfx)"
expect "a defect: with no issue number is UNREADABLE" "PARKED UNREADABLE" "$out"
git -C "$dfwork" push -q origin --delete park-j
git -C "$dfwork" branch -qD park-j
dfpark park-k own-k 'defect: #91: the build breaks' 2
git -C "$dfwork" checkout -qb fixer-91 main
dfplan fix91 91
dfcommit 3 "a plan naming #91"
git -C "$dfwork" checkout -q main
git -C "$dfwork" merge -q --no-ff -m "Merge fixer-91" fixer-91
git -C "$dfwork" rm -q docs/plans/fix91.md
dfpush 0 "retire fix91"
mkdir -p "${dfwork}/docs/plans"
out="$(dfx)"
expect "the full clone resumes it" "PARKED #91 RESUME" "$out"
dfshallow="${TMP}/dfxshallow"
if dfstep "clone dfshallow" git clone -q --depth 1 --no-single-branch -b main \
     "file://${dforigin}" "$dfshallow"; then
  out="$( cd "$dfshallow" && JOHARNESS_CONF="${dfshallow}/joharness.conf" DRAIN_FETCH=0 \
    DISPATCH_FETCH=0 ./joharness.sh dispatch 2>&1 )"
  expect "a block commit this clone cannot read is UNREADABLE" "PARKED UNREADABLE" "$out"
  refute "and never RESUMEs" "PARKED #91 RESUME" "$out"
else
  fail "clone dfshallow: its cases are not run"
fi

# --- a core path: block naming its awaited PR RESUMEs once that PR merges ---
dfplan own-w none; dfplan own-v none; dfplan own-u none
dfpush 3 "own-w, own-v, own-u"
dfpark park-w own-w 'core path: waiting on #77: merge the settings edit' 2
dfpark park-v own-v 'core path: waiting on #7: merge the conf edit' 2
dfpark park-u own-u 'product: waiting on #77: which one?' 2
out="$(dfx)"
if grep -q 'BLOCKED: the human'"'"'s' <<<"$(grep '^  docs/plans/own-w.md' <<<"$out")"; then
  pass "awaited PR open: the core path: block stays the human's"
else
  fail "awaited PR open: the core path: block stays the human's"; indent "$(printf '%s\n' "$out")"; printf '\n'
fi
refute "awaited PR open: no RESUME" "PARKED #77 RESUME" "$out"
expect "awaited PRs open: the wait line names each, with the claim it holds" \
  "            2 pull request(s) wait on a human merge: #7 (own-v), #77 (own-w)" "$out"
refute "and a block on another reason is not on it" "(own-u)" \
  "$(grep 'wait on a human merge' <<<"$out")"
git -C "$dfwork" checkout -qb human/own-w main
printf 'edit\n' >"${dfwork}/core-edit.txt"
dfcommit 1 "the human's core edit"
git -C "$dfwork" checkout -q main
git -C "$dfwork" merge -q --no-ff -m "Merge pull request #77 from example/human/own-w" human/own-w
git -C "$dfwork" push -q origin main
out="$(dfx)"
expect "awaited PR merged: the block RESUMEs, naming the PR" \
  "PARKED #77 RESUME — #77 merged, the human pull request its core path: block waits on" "$out"
expect "awaited PR merged: listed under the verdict" \
  "            PARKED #77 RESUME own-w (park-w): #77 merged, resume it this pass" "$out"
expect "awaited PR merged: it leaves the wait line" \
  "            1 pull request(s) wait on a human merge: #7 (own-v)" "$out"
if grep -q 'BLOCKED: the human'"'"'s' <<<"$(grep '^  docs/plans/own-v.md' <<<"$out")" &&
   ! grep -q 'PARKED #7 ' <<<"$out"; then
  pass "awaited PR #7 is not #77: still the human's"
else
  fail "awaited PR #7 is not #77: still the human's"; indent "$(printf '%s\n' "$out")"; printf '\n'
fi
if grep -q 'BLOCKED: the human'"'"'s' <<<"$(grep '^  docs/plans/own-u.md' <<<"$out")"; then
  pass "awaited PR on another reason: never resumes"
else
  fail "awaited PR on another reason: never resumes"; indent "$(printf '%s\n' "$out")"; printf '\n'
fi
# Resumed, it comes back: its scope is held again.
dfplan over-w none src/own-w
dfpush 0 "a plan on own-w's scope"
out="$(dfx)"
expect "awaited PR merged: a plan overlapping it is held" "HOLD — overlaps own-w on src/own-w (claimed on park-w)" "$out"
out="$(dfx env JOHARNESS_PENDING_SPAWNS=4)"
expect "awaited PR merged, 0 slots: the resume waits" \
  "PARKED #77: #77 merged, resume waits for a slot" "$out"
# Free text after the number, not `:` (a consumer's real next:): #<n> still
# parses — waits while open, RESUMEs once merged.
dfplan own-x none
dfpush 3 "own-x"
dfpark park-x own-x 'core path: waiting on #81 (ci.yml runs the commerce suite): then add the entries, merge' 2
out="$(dfx)"
expect "awaited PR with text after #<n>, open: on the wait line" "#81 (own-x)" \
  "$(grep 'wait on a human merge' <<<"$out")"
git -C "$dfwork" checkout -qb human/own-x main
printf 'edit\n' >"${dfwork}/core-edit-x.txt"
dfcommit 1 "the human's core edit for own-x"
git -C "$dfwork" checkout -q main
git -C "$dfwork" merge -q --no-ff -m "Merge pull request #81 from example/human/own-x" human/own-x
git -C "$dfwork" push -q origin main
out="$(dfx)"
expect "awaited PR with text after #<n>, merged: the block RESUMEs" \
  "PARKED #81 RESUME — #81 merged" "$out"
git -C "$dfwork" push -q origin --delete park-x
git -C "$dfwork" branch -qD park-x
git -C "$dfwork" rm -q docs/plans/own-x.md
dfpush 0 "retire own-x"
# <n> <head> <hours ago> [body]: a first-parent merge commit on the base.
dfmerge() {
  git -C "$dfwork" checkout -qb "side-$1" main
  printf '%s\n' "$1" >"${dfwork}/side-$1.txt"
  dfcommit "$3" "side $1"
  git -C "$dfwork" checkout -q main
  GIT_AUTHOR_DATE="@$((dfnow - $3 * 3600)) +0000" \
    GIT_COMMITTER_DATE="@$((dfnow - $3 * 3600)) +0000" \
    git -C "$dfwork" merge -q --no-ff -m "Merge pull request #$1 from $2" -m "${4:-}" "side-$1"
  git -C "$dfwork" push -q origin main
}
dfplan own-s none; dfplan own-t none; dfplan own-r none
dfpush 6 "own-s, own-t, own-r"
dfmerge 79 example/human/own-s 5
dfpark park-s own-s 'core path: waiting on #79: merge it' 2
dfpark park-t own-t 'core path: waiting on #78: merge it' 2
dfpark park-r own-r 'core path: waiting on #80: merge it' 2
dfmerge 12 example/human/other 1 "Merge pull request #78 from example/human/own-t"
dfmerge 80 example/feature-r 1
out="$(dfx)"
refute "awaited PR merged before the block: no RESUME" "PARKED #79 RESUME" "$out"
expect "awaited PRs not merged stay on the wait line" "#78 (own-t)" \
  "$(grep 'wait on a human merge' <<<"$out")"
refute "a PR merged before the block is no pull request to merge" "#79 (own-s)" \
  "$(grep 'wait on a human merge' <<<"$out")"
refute "awaited PR named only in a merge commit's body: no RESUME" "PARKED #78 RESUME" "$out"
refute "awaited PR from a branch not human/: no RESUME" "PARKED #80 RESUME" "$out"

# --- a block the queue has since absorbed is released (#626) ---------------
# A claim parked on a reason the queue can answer, whose plan the base then
# holds by a needs: edge added AFTER the park: the orchestrator releases it
# with `release`. Every other parked claim stays the human's.
# <plan> <needs stem> <hours ago> [merge]: the base adds the edge, directly or
# through a first-parent merge commit (a pull request).
dfneeds() {
  if [ -n "${4:-}" ]; then
    git -C "$dfwork" checkout -qb "needs-$1" main
    sed -i "s/^effort: high\$/effort: high\nneeds: $2/" "${dfwork}/docs/plans/${1}.md"
    dfcommit "$3" "needs: $2 on $1"
    git -C "$dfwork" checkout -q main
    GIT_AUTHOR_DATE="@$((dfnow - $3 * 3600)) +0000" \
      GIT_COMMITTER_DATE="@$((dfnow - $3 * 3600)) +0000" \
      git -C "$dfwork" merge -q --no-ff -m "Merge pull request #9$3 from example/needs-$1" "needs-$1"
    git -C "$dfwork" push -q origin main
  else
    sed -i "s/^effort: high\$/effort: high\nneeds: $2/" "${dfwork}/docs/plans/${1}.md"
    dfpush "$3" "needs: $2 on $1"
  fi
}
# <plan stem>: its row line.
dfrow() { printf '%s\n' "$out" | grep "^  docs/plans/${1}\.md  "; }
dfplan rel-a none; dfplan rel-b none; dfplan rel-c none; dfplan rel-d none
dfplan rel-e none; dfplan rel-f none; dfplan dep-a none
dfplan rel-g none; dfplan rel-h none; dfplan rel-i none
mkdir -p "${dfwork}/docs/product"
printf -- '---\nrequirement: req-b\n---\n\n## Goal\nFixture.\n' >"${dfwork}/docs/product/req-b.md"
dfpush 8 "rel plans, dep-a, req-b"
dfpark park-rel-a rel-a 'product: dep-a has not landed' 4
dfpark park-rel-b rel-b 'product: req-b is not planned' 4
dfpark park-rel-c rel-c 'product: dep-a has not landed' 2
dfpark park-rel-d rel-d 'money: dep-a needs a paid runner' 4
dfpark park-rel-e rel-e 'product: dep-a has not landed' 4
dfpark park-rel-f rel-f 'product: dep-a has not landed' 4
dfpark park-rel-g rel-g 'interface: which signature for dep-z' 4
dfpark park-rel-h rel-h 'waiting on dep-a' 4
dfpark park-rel-i rel-i 'Money: dep-a needs a paid runner' 4
git -C "$dfwork" checkout -q park-rel-e
sed -i 's/^agent: sonnet$/agent: sonnet\npr: 41/' "${dfwork}/docs/handover/rel-e.md"
dfcommit 3 "rel-e opens a pull request"
git -C "$dfwork" push -q origin park-rel-e
git -C "$dfwork" checkout -q main
dfneeds rel-a dep-a 1 merge
dfneeds rel-b req-b 1
dfneeds rel-c dep-a 3
dfneeds rel-d dep-a 1
dfneeds rel-e dep-a 1
dfneeds rel-g dep-a 1
dfneeds rel-h dep-a 1
dfneeds rel-i dep-a 1
out="$(dfx)"
expect "a needs: edge newer than a product: block: RELEASE, dated by the edge" \
  "RELEASE: the queue holds it by needs: dep-a since $(date -u -d "@$((dfnow - 3600))" +%Y-%m-%d)" "$(dfrow rel-a)"
expect "a requirement as the needs: target: RELEASE" \
  "RELEASE: the queue holds it by needs: req-b since" "$(dfrow rel-b)"
expect "and a release line names the branch, reason and plan" \
  "release   : park-rel-a  queue holds it by needs: dep-a  plan rel-a  since" "$out"
refute "the old row flag is gone" "RELEASABLE" "$out"
expect "and the tail line names both branches" "release DUE: park-rel-a park-rel-b" "$out"
expect "an edge older than the block: still the human's" "BLOCKED: the human's" "$(dfrow rel-c)"
expect "a money: block under a newer edge: still the human's" "BLOCKED: the human's" "$(dfrow rel-d)"
expect "a claim naming a pr: under a newer edge: still the human's" "BLOCKED: the human's" "$(dfrow rel-e)"
expect "a plan with no needs: edge: still the human's" "BLOCKED: the human's" "$(dfrow rel-f)"
expect "a newer edge the block does not name: still the human's" "BLOCKED: the human's" "$(dfrow rel-g)"
expect "a block with no reason word: still the human's, and marked invalid" "INVALID BLOCK?" "$(dfrow rel-h)"
expect "a capitalised Money: block: still the human's" "BLOCKED: the human's" "$(dfrow rel-i)"
for s in rel-c rel-d rel-e rel-f rel-g rel-h rel-i; do
  refute "${s}: no RELEASE" "RELEASE:" "$(dfrow "$s")"
  refute "${s}: no release line" "release   : park-${s} " "$out"
  refute "${s}: not due" "park-${s} " "$(printf '%s\n' "$out" | grep 'release DUE:') "
done
# The human's count holds the releasable out: releasing one moves nothing.
dfblk_before="$(printf '%s\n' "$out" | grep 'manager(s) blocked: report to the human')"
# A session's next: is data: a stem it names that the plan does not need is
# nothing; dep-a is in rel-f's next: and rel-f stays the human's above.
dfrel() { ( cd "$dfwork" && JOHARNESS_CONF="$dfconf" DRAIN_FETCH=0 \
  DISPATCH_FETCH=0 ./joharness.sh release "$@" 2>&1 ); }
dfhead_c="$(git -C "$dforigin" rev-parse park-rel-c)"
out="$(dfrel park-rel-a park-rel-c)"; rc=$?
expect "release writes the listed claim" "release   : park-rel-a  docs/handover/rel-a.md  plan rel-a  held by needs: dep-a" "$out"
expect "release pushes it" "pushed    : park-rel-a" "$out"
expect "release refuses a branch off the list" \
  "refused   : park-rel-c — not in the release report on this read" "$out"
if [ "$rc" -ne 0 ]; then pass "a refused branch makes release exit non-zero"
else fail "a refused branch makes release exit non-zero"; fi
if [ "$(git -C "$dforigin" rev-parse park-rel-c)" = "$dfhead_c" ]; then
  pass "the refused branch is untouched on origin"
else fail "the refused branch is untouched on origin"; fi
reldoc="$(git -C "$dforigin" show park-rel-a:docs/handover/rel-a.md)"
expect "the released claim reads abandoned" "status: abandoned" "$reldoc"
expect "and next: says why" "next: released: held by needs: dep-a;" "$reldoc"
git -C "$dfwork" fetch -q origin "+refs/heads/park-rel-a:refs/remotes/origin/park-rel-a"
out="$(dfx)"
if [ -n "$dfblk_before" ] &&
   [ "$(printf '%s\n' "$out" | grep 'manager(s) blocked: report to the human')" = "$dfblk_before" ]; then
  pass "a release leaves the human's blocked count unchanged"
else
  fail "a release leaves the human's blocked count unchanged (before: ${dfblk_before:-none})"
  indent "$(printf '%s\n' "$out" | grep 'manager(s) blocked')"; printf '\n'
fi
out_q="$( cd "$dfwork" && CLAUDE_PROJECT_DIR="$dfwork" HANDOVER_FETCH=0 \
  QUEUE_MAX_ENTRIES=10000 ./.agents/harness/queue-context.sh 2>/dev/null )"
expect "after release the plan reads blocked by its edge, not claimed" \
  "docs/plans/rel-a.md  [normal, agent: sonnet, effort: high, blocked by: dep-a]" "$out_q"
refute "and dispatch has no in-flight row for it" "  docs/plans/rel-a.md  park-rel-a  " "$out"
refute "and it is due no more" "park-rel-a" "$(printf '%s\n' "$out" | grep 'release DUE:')"
out="$(dfrel park-rel-a)"; rc=$?
expect "a second release of it is refused: no longer on the list" "refused   : park-rel-a" "$out"
out="$(dfrel park-rel-b)"
expect "a requirement-held claim is released too" \
  "release   : park-rel-b  docs/handover/rel-b.md  plan rel-b  held by needs: req-b" "$out"
expect "and reads abandoned on origin" "status: abandoned" \
  "$(git -C "$dforigin" show park-rel-b:docs/handover/rel-b.md)"
git -C "$dfwork" fetch -q origin "+refs/heads/park-rel-b:refs/remotes/origin/park-rel-b"
out_q="$( cd "$dfwork" && CLAUDE_PROJECT_DIR="$dfwork" HANDOVER_FETCH=0 \
  QUEUE_MAX_ENTRIES=10000 ./.agents/harness/queue-context.sh 2>/dev/null )"
expect "and its plan reads blocked by the open requirement, not claimed" \
  "docs/plans/rel-b.md  [normal, agent: sonnet, effort: high, blocked by: req-b (open requirement)]" "$out_q"
# The named item retired after the edge landed: the label is gone from the
# queue, the edge is still in `needs:`, and nothing else would wake the row.
dfplan ret-a none; dfplan ret-b none; dfplan ret-c none; dfplan ret-d none; dfplan ret-e none
dfplan dep-r none; dfplan dep-old none
printf -- '---\nrequirement: req-r\n---\n\n## Goal\nFixture.\n' >"${dfwork}/docs/product/req-r.md"
dfpush 9 "ret plans, dep-r, dep-old, req-r"
git -C "$dfwork" rm -q docs/plans/dep-old.md
dfpush 8 "retire dep-old before any park"
dfpark park-ret-a ret-a 'product: waits on plans dep-r' 5
dfpark park-ret-b ret-b 'product: waits on req-r' 5
dfpark park-ret-c ret-c 'product: waits on dep-typo' 5
dfpark park-ret-d ret-d 'product: which shape for dep-z' 5
dfpark park-ret-e ret-e 'product: waits on dep-old' 5
dfneeds ret-a dep-r 4 merge
dfneeds ret-b req-r 4
dfneeds ret-c dep-typo 4
dfneeds ret-d dep-r 4
dfneeds ret-e dep-old 4
out="$(dfx)"
expect "before it retires the edge reads as held" \
  "RELEASE: the queue holds it by needs: dep-r since" "$(dfrow ret-a)"
git -C "$dfwork" rm -q docs/plans/dep-r.md docs/product/req-r.md
dfpush 1 "retire dep-r and req-r"
out="$(dfx)"
expect "a named plan retired after its newer edge: RELEASE, said as past" \
  "RELEASE: the queue held it by needs: dep-r since $(date -u -d "@$((dfnow - 4 * 3600))" +%Y-%m-%d), now retired" "$(dfrow ret-a)"
expect "a named requirement retired: RELEASE" \
  "RELEASE: the queue held it by needs: req-r since" "$(dfrow ret-b)"
expect "and its release line keeps the shape its readers parse" \
  "release   : park-ret-a  queue held it by needs: dep-r  plan ret-a  since" "$out"
expect "a needs: stem that never was an item: still the human's" "BLOCKED: the human's" "$(dfrow ret-c)"
expect "a retired stem the block does not name: still the human's" "BLOCKED: the human's" "$(dfrow ret-d)"
expect "a stem already retired at the block: the wait is over too: RELEASE" \
  "RELEASE: the queue held it by needs: dep-old since" "$(dfrow ret-e)"
out="$(dfrel)"
expect "the release report lists the retired edge" \
  "release   : park-ret-a  queue held it by needs: dep-r  plan ret-a  since" "$out"
out="$(dfrel park-ret-a)"
expect "release writes the claim of a retired edge" \
  "release   : park-ret-a  docs/handover/ret-a.md  plan ret-a  held by needs: dep-r, now retired" "$out"
expect "its commit says so" "waited on dep-r, which has retired" \
  "$(git -C "$dforigin" log -1 --format=%s park-ret-a)"
reldoc="$(git -C "$dforigin" show park-ret-a:docs/handover/ret-a.md)"
expect "it reads abandoned" "status: abandoned" "$reldoc"
expect "and next: says the stem retired" "next: released: needs: dep-r has retired;" "$reldoc"
git -C "$dfwork" fetch -q origin "+refs/heads/park-ret-a:refs/remotes/origin/park-ret-a"
out_q="$( cd "$dfwork" && CLAUDE_PROJECT_DIR="$dfwork" HANDOVER_FETCH=0 \
  QUEUE_MAX_ENTRIES=10000 ./.agents/harness/queue-context.sh 2>/dev/null )"
expect "and the queue offers the plan, neither claimed nor blocked" \
  "docs/plans/ret-a.md  [normal, agent: sonnet, effort: high]" "$out_q"
# Two claims on one branch, one plan: dispatch judges the branch on one file,
# and release writes only a file whose OWN next: is an answerable block on
# the stem — never the money: block beside it.
dfplan rel-j none; dfplan interface none
dfpush 8 "rel-j, a plan named like a reason word"
git -C "$dfwork" checkout -qb park-rel-j origin/main
mkdir -p "${dfwork}/docs/handover"
for w in rj-a rj-b; do
  printf -- '---\nworkstream: %s\nstatus: in-progress\nbranch: park-rel-j\nplan: rel-j\nsession: https://example.invalid/session_%s\nagent: sonnet\nupdated: 2026-01-02\nnext: Build it\n---\n\n## Goal\nFixture.\n' \
    "$w" "$w" >"${dfwork}/docs/handover/${w}.md"
done
dfcommit 5 "claim rel-j twice"
sed -i 's/^status: in-progress$/status: blocked/; s/^next: Build it$/next: product: dep-a has not landed/' \
  "${dfwork}/docs/handover/rj-a.md"
sed -i 's/^status: in-progress$/status: blocked/; s/^next: Build it$/next: money: dep-a needs a paid runner/' \
  "${dfwork}/docs/handover/rj-b.md"
dfcommit 4 "park both"
git -C "$dfwork" push -qu origin park-rel-j
git -C "$dfwork" checkout -q main
dfneeds rel-j dep-a 1
out="$(dfx)"
expect "two claims, one plan: the judged product: block is RELEASE" \
  "RELEASE: the queue holds it by needs: dep-a" "$(dfrow rel-j)"
out="$(dfrel park-rel-j)"
expect "release writes the product: claim" "release   : park-rel-j  docs/handover/rj-a.md  plan rel-j" "$out"
expect "and skips the money: claim on its own words" \
  "skip      : park-rel-j  docs/handover/rj-b.md — its own next: is not a block on dep-a" "$out"
expect "which stays blocked on origin" "status: blocked" \
  "$(git -C "$dforigin" show park-rel-j:docs/handover/rj-b.md)"
# A stem spelled like the reason word is not named by it.
dfplan rel-k none
dfpush 6 "rel-k"
dfpark park-rel-k rel-k 'interface: which signature' 4
dfneeds rel-k interface 1
out="$(dfx)"
expect "a stem equal to the reason word: still the human's" "BLOCKED: the human's" "$(dfrow rel-k)"


# --- a park on an unplanned defect makes the clerk due early ---------------
# Its own repo: the clerk cycle must read live (clerk.md present, a fetch that
# reaches refs/heads/*), and the clerk's landing date is the question.
ckwork="${TMP:?sourced by selftest.sh}/ckwork"
ckorigin="${TMP}/ckorigin.git"
git init -q --bare "$ckorigin"
git init -q "$ckwork"
git -C "$ckwork" symbolic-ref HEAD refs/heads/main
mkdir -p "${ckwork}/docs/plans" "${ckwork}/docs/handover" "${ckwork}/.claude/commands" \
  "${ckwork}/.agents/harness" "${ckwork}/.agents/env/none"
cp "${ROOT}/joharness.sh" "${ckwork}/joharness.sh"
cp "${ROOT}/.agents/harness/queue-context.sh" \
   "${ROOT}/.agents/harness/handover-context.sh" "${ckwork}/.agents/harness/"
printf '# none\n' >"${ckwork}/.agents/env/none/AGENTS.md"
printf '# clerk\n' >"${ckwork}/.claude/commands/clerk.md"
ckconf="${ckwork}/joharness.conf"
printf 'JOHARNESS_ENV=none\n' >"$ckconf"
cknow="$(date +%s)"
# <hours ago> <message>
ckcommit() {
  git -C "$ckwork" add -A
  GIT_AUTHOR_DATE="@$((cknow - $1 * 3600)) +0000" \
    GIT_COMMITTER_DATE="@$((cknow - $1 * 3600)) +0000" \
    git -C "$ckwork" commit -qm "$2"
}
# <stem> <issue|none>
ckplan() {
  printf -- '---\nplan: %s\nurgency: normal\nagent: sonnet\neffort: high\nissue: %s\nscope: src/%s\n---\n\n## Goal\nFixture.\n' \
    "$1" "$2" "$1" >"${ckwork}/docs/plans/${1}.md"
}
# <branch> <hours ago> [commit hours ago]: a clerk's pull request merged on
# the first parent; its one commit dated the merge's time, or earlier.
ckland() {
  git -C "$ckwork" checkout -qb "$1" main
  printf '%s\n' "$1" >"${ckwork}/${1}.txt"
  ckcommit "${3:-$2}" "clerk pass $1"
  git -C "$ckwork" checkout -q main
  GIT_AUTHOR_DATE="@$((cknow - $2 * 3600)) +0000" \
    GIT_COMMITTER_DATE="@$((cknow - $2 * 3600)) +0000" \
    git -C "$ckwork" merge -q --no-ff -m "Merge pull request #5 from o/$1" "$1"
  git -C "$ckwork" push -q origin main
}
ckplan own-p none; ckplan own-q none
ckcommit 200 "base"
git -C "$ckwork" remote add origin "$ckorigin"
git -C "$ckwork" push -qu origin main
ckland clerk-20260101 3
# <branch> <own plan> <next:> <hours ago>: claim, then park.
ckpark() {
  git -C "$ckwork" checkout -qb "$1" origin/main
  mkdir -p "${ckwork}/docs/handover"
  printf -- '---\nworkstream: %s\nstatus: in-progress\nbranch: %s\nplan: %s\nsession: https://example.invalid/session_%s\nagent: sonnet\nupdated: 2026-01-02\nnext: Build it\n---\n\n## Goal\nFixture.\n' \
    "$2" "$1" "$2" "$2" >"${ckwork}/docs/handover/${2}.md"
  ckcommit "$(($4 + 1))" "claim $2"
  sed -i "s/^status: in-progress\$/status: blocked/; s/^next: Build it\$/next: $3/" \
    "${ckwork}/docs/handover/${2}.md"
  ckcommit "$4" "park $2"
  git -C "$ckwork" push -qu origin "$1"
  git -C "$ckwork" checkout -q main
}
ckx() { ( cd "$ckwork" && JOHARNESS_CONF="$ckconf" DRAIN_FETCH=0 "$@" ./joharness.sh dispatch 2>&1 ); }
ckc() { ( cd "$ckwork" && JOHARNESS_CONF="$ckconf" ./joharness.sh clerk 2>&1 ); }

out="$(ckx)"
expect "no park: the cadence alone, 3h of 24h" "clerk     : not due — 3h since the last clerk landed" "$out"
ckpark park-p own-p 'defect: #31: the build breaks' 2
out="$(ckx)"
expect "a park on an unplanned issue past the knob makes the clerk DUE, naming why" \
  "clerk     : DUE — PARKED #31 unplanned 2h after its first park (>= 1h: JOHARNESS_DEFECT_CLERK_HOURS), ahead of the cadence: 3h since the last clerk landed" "$out"
expect "and the tail line spawns it, naming the park" \
  "clerk DUE (PARKED #31 unplanned, JOHARNESS_DEFECT_CLERK_HOURS): spawn ONE clerk (agent: sonnet) on /clerk" "$out"
expect "the park itself still reads PARKED" "PARKED #31: a defect's, holds no slot" "$out"
out="$(ckx env GIT_LITERAL_PATHSPECS=1)"
expect "a caller's literal pathspecs do not hide the park" \
  "clerk     : DUE — PARKED #31 unplanned" "$out"
out="$(ckc)"
expect "clerk reads the same early due as dispatch: one reader" \
  "cadence   : DUE — PARKED #31 unplanned 2h after its first park" "$out"
out="$(ckx env JOHARNESS_DEFECT_CLERK_HOURS=0)"
expect "JOHARNESS_DEFECT_CLERK_HOURS=0: the cadence only" \
  "clerk     : not due — 3h since the last clerk landed" "$out"
refute "and nothing spawns" "spawn ONE clerk" "$out"
out="$(ckx env JOHARNESS_DEFECT_CLERK_HOURS=3)"
expect "a park younger than the knob: not due" "clerk     : not due — 3h since" "$out"
out="$(ckx env JOHARNESS_CLERK_HOURS=0)"
expect "JOHARNESS_CLERK_HOURS=0: off stays off" "clerk     : off — JOHARNESS_CLERK_HOURS=0" "$out"
refute "and nothing spawns off" "spawn ONE clerk" "$out"
out="$(ckx env JOHARNESS_MAX_MANAGERS=0)"
expect "the human's pause holds an early clerk too" "clerk due, held — JOHARNESS_MAX_MANAGERS=0" "$out"
out="$(ckx env DISPATCH_FETCH=0)"
expect "no fresh view holds it too" "clerk due, held — no fresh view of every branch" "$out"
out="$(ckx env JOHARNESS_DEFECT_PLAN_HOURS=1)"
expect "UNPLANNED already reaches the human" "PARKED #31 UNPLANNED" "$out"
expect "and calls no early clerk" "clerk     : not due — 3h since" "$out"

# Issue 976: the only plan naming #31 sits on a stale clerk branch.
git -C "$ckwork" checkout -qb clerk-20250101 main
ckplan fix31-left 31
ckcommit 199 "a plan naming #31, left behind"
git -C "$ckwork" push -qu origin clerk-20250101
git -C "$ckwork" checkout -q main
out="$(ckx)"
expect "a plan only a stale clerk branch holds: the clerk is still due early" \
  "clerk     : DUE — PARKED #31 unplanned" "$out"
git -C "$ckwork" push -q origin --delete clerk-20250101
git -C "$ckwork" branch -qD clerk-20250101

# A clerk in flight: no second one.
git -C "$ckwork" checkout -qb clerk-20260102 main
printf 'x\n' >"${ckwork}/inflight.txt"
git -C "$ckwork" add -A; git -C "$ckwork" commit -qm "clerk in flight"
git -C "$ckwork" push -qu origin clerk-20260102
git -C "$ckwork" checkout -q main
out="$(ckx)"
expect "a clerk in flight: IN FLIGHT, the early clock beside it" \
  "clerk     : IN FLIGHT, so none is due. Clock: due PARKED #31" "$out"
refute "and no second clerk" "spawn ONE clerk" "$out"
git -C "$ckwork" push -q origin --delete clerk-20260102
git -C "$ckwork" branch -qD clerk-20260102

# A clerk in flight since before the first park, nothing pushed since: it
# cannot merge, and the park-called clerk does not wait on it.
# <branch> <seconds ago>: a clerk's one commit, pushed.
ckfly() {
  git -C "$ckwork" checkout -qb "$1" main
  printf '%s\n' "$1" >"${ckwork}/${1}.txt"
  git -C "$ckwork" add -A
  GIT_AUTHOR_DATE="@$((cknow - $2)) +0000" GIT_COMMITTER_DATE="@$((cknow - $2)) +0000" \
    git -C "$ckwork" commit -qm "clerk pass $1"
  git -C "$ckwork" push -qu origin "$1"
  git -C "$ckwork" checkout -q main
}
ckgone() {
  git -C "$ckwork" push -q origin --delete "$1"
  git -C "$ckwork" branch -qD "$1"
}
ckfly clerk-20260107 9000
out="$(ckx)"
expect "a clerk whose tip predates the park: DUE all the same" \
  "clerk     : DUE — PARKED #31 unplanned" "$out"
expect "naming the clerk it yields to" "yielded   : holds no clerk back — its tip predates the first park on #31" "$out"
expect "and the tail line spawns the park-called clerk" "clerk DUE (PARKED #31 unplanned" "$out"
out="$(ckc)"
expect "clerk reads it the same: DUE" "cadence   : DUE — PARKED #31 unplanned" "$out"
refute "and no IN FLIGHT line" "IN FLIGHT" "$out"
expect "it names the yielded clerk" "clerk-20260107  tip-2h  yielded" "$out"
out="$(ckx env JOHARNESS_DEFECT_CLERK_HOURS=0)"
expect "JOHARNESS_DEFECT_CLERK_HOURS=0: in flight, as before" \
  "clerk     : IN FLIGHT, so none is due" "$out"
out="$(ckx env JOHARNESS_CLERK_HOURS=2)"
expect "the cadence due: it yields all the same" \
  "yielded   : holds no clerk back — its tip predates the first park on #31" "$out"
expect "and the clerk is DUE" "clerk     : DUE — 3h since the last clerk landed" "$out"
ckgone clerk-20260107
# A tip a second after the park, in its own minute: in flight, never yielded.
ckfly clerk-20260113 7199
out="$(ckc)"
refute "a tip just after the park never yields" "yielded" "$out"
ckgone clerk-20260113
ckfly clerk-20260107 9000
# Two in flight from before the park: neither yields, at most two clerks.
ckfly clerk-20260110 8000
out="$(ckx)"
expect "two stale clerks in flight: IN FLIGHT" "clerk     : IN FLIGHT, so none is due. Clock: due PARKED #31" "$out"
out="$(ckc)"
refute "and neither yields" "yielded" "$out"
ckgone clerk-20260110
# The park-called clerk pushed after the park: never yields, so never a third.
ckfly clerk-20260108 60
out="$(ckx)"
expect "two clerks in flight: IN FLIGHT" "clerk     : IN FLIGHT, so none is due. Clock: due PARKED #31" "$out"
refute "and no third clerk" "spawn ONE clerk" "$out"
ckgone clerk-20260108
# Its twin check: the yielded clerk pushed nothing since this pass began.
git -C "$ckwork" checkout -qb clerk-20260109 main
printf 'p\n' >"${ckwork}/clerk-20260109.txt"
ckplan fix31b 31
git -C "$ckwork" add -A; git -C "$ckwork" commit -qm "park-called clerk plans #31"
git -C "$ckwork" push -qu origin clerk-20260109
out="$( cd "$ckwork" && JOHARNESS_CONF="$ckconf" ./joharness.sh role clerk --twin 2>&1 )"
expect "the park-called clerk passes its twin check" "GO clerk-20260109" "$out"
out="$( cd "$ckwork" && JOHARNESS_CONF="$ckconf" JOHARNESS_DEFECT_CLERK_HOURS=0 ./joharness.sh role clerk --twin 2>&1 )"
expect "JOHARNESS_DEFECT_CLERK_HOURS=0: the twin rule as before" "STOP: TWIN clerk-20260107" "$out"
git -C "$ckwork" checkout -q main
ckgone clerk-20260109
ckgone clerk-20260107
# A yielded clerk holding a claim (role clerk --claim): its other issues are
# still listed, so the park-called clerk skips them; the parked one is not. Its
# own twin check finds its row: a park since its claim ends no pass.
git -C "$ckwork" checkout -qb clerk-20260114 main
GIT_AUTHOR_DATE="@$((cknow - 9000)) +0000" GIT_COMMITTER_DATE="@$((cknow - 9000)) +0000" \
  git -C "$ckwork" commit -q --allow-empty -m "clerk: claim issues" -m "Issues: 31, 50"
git -C "$ckwork" push -qu origin clerk-20260114
out="$(ckc)"
expect "a claimed clerk yields too" "clerk-20260114  tip-2h  yielded" "$out"
expect "its other claim is still listed" "claiming  : #50 (clerk-20260114)" "$out"
refute "the parked issue is free for the clerk it called" "claiming  : #31" "$out"
out="$( cd "$ckwork" && JOHARNESS_CONF="$ckconf" ./joharness.sh role clerk --twin 2>&1 )"
expect "its own twin check still finds its row" "GO clerk-20260114" "$out"
git -C "$ckwork" checkout -q main
ckgone clerk-20260114
# Two parks: #31 planned on a live branch, #32 not. The yield reads #32's
# park, and so does the park-called clerk's twin check.
git -C "$ckwork" checkout -qb plan-31b main
ckplan fix31c 31
ckcommit 1 "a plan naming #31"
git -C "$ckwork" push -qu origin plan-31b
git -C "$ckwork" checkout -q main
cksha2="$(git -C "$ckwork" rev-parse main)"
ckplan own-t none
ckcommit 3 "own-t"
git -C "$ckwork" push -q origin main
ckpark park-t own-t 'defect: #32: the lint breaks' 1
ckfly clerk-20260111 5400
out="$(ckc)"
expect "two parks: the clerk yields on the unplanned one" \
  "yielded   : holds no clerk back — its tip predates the first park on #32" "$out"
git -C "$ckwork" checkout -qb clerk-20260112 main
ckplan fix32 32
git -C "$ckwork" add -A; git -C "$ckwork" commit -qm "park-called clerk plans #32"
git -C "$ckwork" push -qu origin clerk-20260112
out="$( cd "$ckwork" && JOHARNESS_CONF="$ckconf" ./joharness.sh role clerk --twin 2>&1 )"
expect "its twin check reads the same park: GO" "GO clerk-20260112" "$out"
git -C "$ckwork" checkout -q main
# Both parks unplanned, one yielded clerk claiming both: both are free.
for b in clerk-20260112 clerk-20260111 plan-31b; do ckgone "$b"; done
git -C "$ckwork" checkout -qb clerk-20260115 main
GIT_AUTHOR_DATE="@$((cknow - 9000)) +0000" GIT_COMMITTER_DATE="@$((cknow - 9000)) +0000" \
  git -C "$ckwork" commit -q --allow-empty -m "clerk: claim issues" -m "Issues: 31, 32, 50"
git -C "$ckwork" push -qu origin clerk-20260115
git -C "$ckwork" checkout -q main
out="$(ckc)"
expect "two parks, one clerk due for both" "and #32 too" "$out"
expect "its claim on neither is listed" "claiming  : #50 (clerk-20260115)" "$out"
refute "the older parked issue is free" "claiming  : #31" "$out"
refute "and so is the newer" "claiming  : #32" "$out"
for b in clerk-20260115 park-t; do ckgone "$b"; done
git -C "$ckwork" reset -q --hard "$cksha2"
git -C "$ckorigin" update-ref refs/heads/main "$cksha2"

# A clerk landed after the first park had its chance: the cadence again. The
# landing is undone after, on the fixture's own origin.
cksha="$(git -C "$ckwork" rev-parse main)"
ckland clerk-20260103 0
out="$(ckx)"
expect "a clerk landed since the park: the cadence only" \
  "clerk     : not due — 0h since the last clerk landed" "$out"
refute "and no early clerk" "spawn ONE clerk" "$out"
git -C "$ckwork" reset -q --hard "$cksha"
git -C "$ckorigin" update-ref refs/heads/main "$cksha"
git -C "$ckwork" branch -qD clerk-20260103
out="$(ckx)"
expect "undone: DUE again" "clerk     : DUE — PARKED #31 unplanned" "$out"
# A clerk that read the issues before the park, landing after it, never saw
# the issue: its first commit, less the knob, dates its read, not its merge.
ckland clerk-20260104 1 3
out="$(ckx env JOHARNESS_DEFECT_RECHECK_HOURS=0)"
expect "a clerk cut before the park, merged after: still DUE" \
  "clerk     : DUE — PARKED #31 unplanned" "$out"
git -C "$ckwork" reset -q --hard "$cksha"
git -C "$ckorigin" update-ref refs/heads/main "$cksha"
git -C "$ckwork" branch -qD clerk-20260104
# Its first commit 30m after the park, less the knob: read before it.
git -C "$ckwork" checkout -qb clerk-20260106 main
printf 'y\n' >"${ckwork}/clerk-20260106.txt"
git -C "$ckwork" add -A
GIT_AUTHOR_DATE="@$((cknow - 5400)) +0000" GIT_COMMITTER_DATE="@$((cknow - 5400)) +0000" \
  git -C "$ckwork" commit -qm "clerk pass clerk-20260106"
git -C "$ckwork" checkout -q main
GIT_AUTHOR_DATE="@$((cknow - 3600)) +0000" GIT_COMMITTER_DATE="@$((cknow - 3600)) +0000" \
  git -C "$ckwork" merge -q --no-ff -m "Merge pull request #7 from o/clerk-20260106" clerk-20260106
git -C "$ckwork" push -q origin main
out="$(ckx env JOHARNESS_DEFECT_RECHECK_HOURS=0)"
expect "a first commit 30m after the park, less the knob: still DUE" \
  "clerk     : DUE — PARKED #31 unplanned" "$out"
git -C "$ckwork" reset -q --hard "$cksha"
git -C "$ckorigin" update-ref refs/heads/main "$cksha"
git -C "$ckwork" branch -qD clerk-20260106
# Two parks on #31 are one issue; a park on #32 is named beside it.
ckplan own-r none; ckplan own-s none
ckcommit 3 "own-r, own-s"
git -C "$ckwork" push -q origin main
ckpark park-r own-r 'defect: #31: the build breaks too' 2
out="$(ckx)"
refute "a second park on #31 is no second issue" "too" "$(printf '%s\n' "$out" | grep '^clerk     :')"
# 1h, younger than #31's: equal ages can reorder across a minute rollover.
ckpark park-s own-s 'defect: #32: the lint breaks' 1
out="$(ckx)"
expect "a park on another issue is named beside it" "and #32 too" "$out"
for b in park-r park-s; do
  git -C "$ckwork" push -q origin --delete "$b"
  git -C "$ckwork" branch -qD "$b"
done

# A no-op pushed after the park, by a pass that may have read before it:
# dated the knob back, it never saw #31. One pushed past the knob after it did.
git -C "$ckwork" push -q origin "main:refs/heads/clerk-noop-$(date -u -d "@$((cknow - 5400))" +%Y%m%dT%H%M%SZ)"
git -C "$ckwork" fetch -q origin
out="$(ckx)"
expect "a no-op 30m after the park, its read unknown: still DUE" \
  "clerk     : DUE — PARKED #31 unplanned" "$out"
expect "the cadence dates from it all the same" "the last clerk pass found nothing to plan" "$out"
git -C "$ckwork" push -q origin "main:refs/heads/clerk-noop-$(date -u -d "@$((cknow - 600))" +%Y%m%dT%H%M%SZ)"
git -C "$ckwork" fetch -q origin
out="$(ckx env JOHARNESS_DEFECT_CLERK_HOURS=1)"
refute "a no-op past the knob after the park: no early clerk" "spawn ONE clerk" "$out"
for r in $(git -C "$ckorigin" for-each-ref --format='%(refname)' 'refs/heads/clerk-noop-*'); do
  git -C "$ckorigin" update-ref -d "$r"
done
git -C "$ckwork" fetch -q --prune origin

# Fail closed: a plan scan git cannot read is no "unplanned".
git -C "$ckwork" checkout -qb plan-x main
ckplan fixx 99
ckcommit 1 "a plan naming #99"
git -C "$ckwork" push -qu origin plan-x
git -C "$ckwork" checkout -q main
ckblob="$(git -C "$ckwork" rev-parse plan-x:docs/plans/fixx.md)"
ckobj="${ckwork}/.git/objects/${ckblob:0:2}/${ckblob:2}"
mv "$ckobj" "${ckobj}.away"
out="$(ckc)"
refute "an unreadable plan scan makes nothing due early" "cadence   : DUE — PARKED" "$out"
expect "and the clerk reads its planned list UNREADABLE" "UNREADABLE" "$out"
mv "${ckobj}.away" "$ckobj"
out="$(ckc)"
expect "readable again: DUE" "cadence   : DUE — PARKED #31" "$out"
git -C "$ckwork" push -q origin --delete plan-x
git -C "$ckwork" branch -qD plan-x

# A plan naming #31 on a live branch, then on the base: no early due.
git -C "$ckwork" checkout -qb plan-31 main
ckplan fix31 31
ckcommit 1 "a plan naming #31"
git -C "$ckwork" push -qu origin plan-31
git -C "$ckwork" checkout -q main
out="$(ckx)"
expect "a branch plan names #31: the cadence only" "clerk     : not due — 3h since" "$out"
git -C "$ckwork" push -q origin --delete plan-31
git -C "$ckwork" branch -qD plan-31
ckplan fix31 31
ckcommit 1 "fix31 on the base"
git -C "$ckwork" push -q origin main
out="$(ckx)"
expect "a base plan names #31: the cadence only" "clerk     : not due — 3h since" "$out"
refute "and nothing spawns" "spawn ONE clerk" "$out"

# --- two parks on one issue whose fix has not retired hold every spawn row --------------
# A red base every new manager hits at finish (gx, 2026-10-29): spawn none
# onto it until the issue's fix retires. Its own repo, the df helpers reused.
dfwork="${TMP}/dhwork"
dforigin="${TMP}/dhorigin.git"
git init -q --bare "$dforigin"
git init -q "$dfwork"
git -C "$dfwork" symbolic-ref HEAD refs/heads/main
mkdir -p "${dfwork}/docs/plans" "${dfwork}/docs/handover" \
  "${dfwork}/.agents/harness" "${dfwork}/.agents/env/none"
cp "${ROOT}/joharness.sh" "${dfwork}/joharness.sh"
cp "${ROOT}/.agents/harness/queue-context.sh" \
   "${ROOT}/.agents/harness/handover-context.sh" "${dfwork}/.agents/harness/"
printf '# none\n' >"${dfwork}/.agents/env/none/AGENTS.md"
dfconf="${dfwork}/joharness.conf"
printf 'JOHARNESS_ENV=none\n' >"$dfconf"
dfcommit 200 "base"
git -C "$dfwork" remote add origin "$dforigin"
git -C "$dfwork" push -qu origin main
dfplan dh-a none; dfplan dh-b none; dfplan dh-free none
dfpush 3 "dh-a, dh-b, dh-free"
dfpark dh-park-a dh-a 'defect: #41: the base is red' 2
out="$(dfx)"
expect "one park on an unplanned issue holds nothing" \
  "verdict   : NOT DRAINED — 2 free item(s) now" "$out"
refute "and no row reads a red base" "red base" "$out"
dfpark dh-park-b dh-b 'defect: #41: the base is red too' 2
out="$(dfx)"
expect "two parks on one unplanned issue hold the spawn row, naming it" \
  "docs/plans/dh-free.md (agent: sonnet)  HOLD — red base: #41 (2 parked), its fix not retired" "$out"
expect "the verdict names the issue and spawns no manager" \
  "verdict   : DEFECT-BOUND — 1 item(s) held: red base, #41 (2 parked), its fix not retired: spawn no manager" "$out"
expect "a hold is never a slot: the item stays queued" \
  "1 item(s) on HOLD behind a red base (#41 (2 parked)): not counted as free, still queued" "$out"
refute "and never a surveyor" "OVERLAP-BOUND" "$out"
expect "nothing in flight, nothing due: the hold exits" \
  "its fix not retired: spawn no manager, exit; the heartbeat re-seeds" "$out"
# An aged edge beside the hold: its pull request is unread, so no exit.
git -C "$dfwork" checkout -qb dh-edge main
git -C "$dfwork" rm -q docs/plans/dh-free.md
dfcommit 10 "retire dh-free"
git -C "$dfwork" push -qu origin dh-edge
git -C "$dfwork" checkout -q main
dfplan dh-free2 none
dfpush 1 "dh-free2"
out="$(dfx env JOHARNESS_DEFECT_RECHECK_HOURS=0)"
expect "an aged edge beside the hold: no exit, its pull request first" \
  "spawn no manager; 1 aged edge: look up its pull request first" "$out"
git -C "$dfwork" push -q origin --delete dh-edge
git -C "$dfwork" branch -qD dh-edge
git -C "$dfwork" update-ref -d refs/remotes/origin/dh-edge
# A plan naming #41 is no fix yet: the base stays red until it retires
# (chrsctl/gx, 2026-11-10, #1449: four managers spawned behind a planned fix,
# each parked within minutes). On a live branch it lifts nothing.
git -C "$dfwork" checkout -qb dh-clerk main
dfplan fix41 41
dfcommit 1 "a plan naming #41"
git -C "$dfwork" push -qu origin dh-clerk
git -C "$dfwork" checkout -q main
out="$(dfx)"
expect "a branch plan naming #41 keeps the hold" \
  "docs/plans/dh-free2.md (agent: sonnet)  HOLD — red base: #41 (2 parked), its fix not retired" "$out"
git -C "$dfwork" push -q origin --delete dh-clerk
git -C "$dfwork" branch -qD dh-clerk
git -C "$dfwork" update-ref -d refs/remotes/origin/dh-clerk
# On the base: the fix itself spawns, every other row stays held.
dfplan fix41 41
dfpush 1 "fix41 on the base"
out="$(dfx)"
expect "a base plan naming #41: the fix spawns" \
  "verdict   : NOT DRAINED — 1 free item(s) now" "$out"
expect "and its row is free" "  docs/plans/fix41.md (agent: sonnet)"$'\n' "$out"
expect "every other row stays held" \
  "docs/plans/dh-free2.md (agent: sonnet)  HOLD — red base: #41 (2 parked), its fix not retired" "$out"
refute "and no DEFECT-BOUND while the fix is free" "DEFECT-BOUND" "$out"
# The fix's own manager parked on another defect #43: under the hold every
# parked issue's plan is a fix, so #43's spawns (chrsctl/gx, 2026-12-02:
# #2354's fix parked on #2361, and #2361's fix sat held behind it until a
# human lifted it).
dfplan fix43 43; dfplan fix44 44; dfplan dh-other 45
dfpush 1 "fix43, fix44, dh-other"
dfpark dh-fixer41 fix41 'defect: #43: the fix needs this first' 1
out="$(dfx env JOHARNESS_MAX_MANAGERS=8)"
# The row itself, never a needle ending in a newline: grep -F reads that as
# a second, empty pattern, which every output matches.
dhrow() { printf '%s\n' "$2" | grep "^  docs/plans/$1\.md (agent: "; }
expect "a plan naming the issue the fix is parked on is listed" \
  "  docs/plans/fix43.md (agent: sonnet)" "$(dhrow fix43 "$out")"
refute "and fix43 spawns under the hold" "HOLD" "$(dhrow fix43 "$out")"
expect "a plan naming neither stays held" \
  "docs/plans/dh-free2.md (agent: sonnet)  HOLD — red base: #41 (2 parked), its fix not retired" "$out"
expect "a plan naming an unrelated issue stays held" \
  "docs/plans/dh-other.md (agent: sonnet)  HOLD — red base: #41 (2 parked)" "$out"
expect "a plan naming an issue no fix waits on stays held" \
  "docs/plans/fix44.md (agent: sonnet)  HOLD — red base: #41 (2 parked)" "$out"
# Two levels: #43's fix parked on #44 — #44 is parked, so its fix spawns.
dfpark dh-fixer43 fix43 'defect: #44: and this before that' 1
out="$(dfx env JOHARNESS_MAX_MANAGERS=8)"
expect "a fix parked in turn: #44's fix is listed" \
  "  docs/plans/fix44.md (agent: sonnet)" "$(dhrow fix44 "$out")"
refute "and fix44 spawns under the hold" "HOLD" "$(dhrow fix44 "$out")"
expect "and the unrelated plan stays held" \
  "docs/plans/dh-other.md (agent: sonnet)  HOLD — red base: #41 (2 parked)" "$out"
# A cycle: #44's fix parked back on #43. Bounded, so a dispatch that never
# stops is a red, not a hang.
dfpark dh-fixer44 fix44 'defect: #43: round and round' 1
out="$(dfx timeout 120 env JOHARNESS_MAX_MANAGERS=8)"
expect "a cycle of parked fixes still ends in a verdict" "verdict   : " "$out"
expect "and the unrelated plan stays held" \
  "docs/plans/dh-other.md (agent: sonnet)  HOLD — red base: #41 (2 parked)" "$out"
# One park beside the red base, by a manager whose plan is no fix: its
# issue is a measured red too, so its fix spawns under the hold
# (chrsctl/gx, 2026-12-09: #2636, one park, its fix held behind #2635's
# while both reds sat in the suite #2635's fix finishes on).
dfplan dh-np none; dfplan fix46 46; dfplan fix47 47
dfpush 1 "dh-np, fix46, fix47"
dfpark dh-np-park dh-np 'defect: #46: unrelated' 2
git -C "$dfwork" checkout -q dh-np-park
sed -i 's/^issue: none$/issue: 41/' "${dfwork}/docs/plans/dh-np.md"
dfcommit 1 "dh-np names #41 on its branch only"
git -C "$dfwork" push -q origin dh-np-park
git -C "$dfwork" checkout -q main
out="$(dfx env JOHARNESS_MAX_MANAGERS=8)"
expect "a non-fix manager's park is in view" "PARKED #46" "$out"
expect "the hold is still #41's alone" \
  "docs/plans/fix47.md (agent: sonnet)  HOLD — red base: #41 (2 parked)" "$out"
expect "a plan naming the one-park issue is listed" \
  "  docs/plans/fix46.md (agent: sonnet)" "$(dhrow fix46 "$out")"
refute "and fix46 spawns under the hold" "HOLD" "$(dhrow fix46 "$out")"
git -C "$dfwork" push -q origin --delete dh-np-park
git -C "$dfwork" branch -qD dh-np-park
git -C "$dfwork" update-ref -d refs/remotes/origin/dh-np-park
git -C "$dfwork" rm -q docs/plans/dh-np.md docs/plans/fix46.md docs/plans/fix47.md
dfpush 1 "drop dh-np, fix46, fix47"
for b in dh-fixer41 dh-fixer43 dh-fixer44; do
  git -C "$dfwork" push -q origin --delete "$b"
  git -C "$dfwork" branch -qD "$b"
  git -C "$dfwork" update-ref -d "refs/remotes/origin/$b"
done
git -C "$dfwork" rm -q docs/plans/fix43.md docs/plans/fix44.md docs/plans/dh-other.md
dfpush 1 "drop fix43, fix44, dh-other"
# The fix retires on the base's first parent: RESUME, and the hold lifts.
git -C "$dfwork" rm -q docs/plans/fix41.md
dfpush 0 "retire fix41"
out="$(dfx)"
expect "the fix retired: the parks resume" "PARKED #41 RESUME" "$out"
refute "and no hold" "red base" "$out"

# --- one defect filed twice: a plan naming both issues ----------------------
# chrsctl/gx, 2026-11-10: #1449 and #1450 were one defect, the fix named
# #1449 alone, and the park on #1450 never resumed. A plan's `issue:` takes a
# list; every number on it marks the fix row and resumes its parks.
dfplan dt-a none; dfplan dt-b none; dfplan dt-c none
dfpush 3 "dt-a, dt-b, dt-c"
dfpark dt-park-a dt-a 'defect: #62: the base is red' 2
dfpark dt-park-b dt-b 'defect: #62: the twin issue' 2
# The list's FIRST number too: `ok 61 62` once matched only the later ones.
dfpark dt-park-c dt-c 'defect: #61: the first twin' 2
out="$(dfx)"
expect "two parks on #62 hold the spawn rows" "red base: #62 (2 parked)" "$out"
# The fix on the base names #62 second in its list: it is the fix, it spawns.
dfplan fix6162 '61, 62'
dfpush 1 "fix6162 on the base"
out="$(dfx)"
expect "a base plan naming 61, 62 is #62's fix: its row is free" \
  "  docs/plans/fix6162.md (agent: sonnet)"$'\n' "$out"
expect "every other row stays held" \
  "docs/plans/dh-free2.md (agent: sonnet)  HOLD — red base: #62 (2 parked)" "$out"
git -C "$dfwork" rm -q docs/plans/fix6162.md
dfpush 0 "retire fix6162"
out="$(dfx env JOHARNESS_MAX_MANAGERS=8)"
expect "a retired plan naming 61, 62 resumes a park on #62" \
  "PARKED #62 RESUME — the fix retired (fix6162)" "$out"
expect "and a park on its first number, #61" \
  "PARKED #61 RESUME — the fix retired (fix6162)" "$out"
refute "and the hold on #62 lifts" "red base: #62" "$out"

# --- a defect: on the plan's OWN issue is no park --------------------------
# chrsctl/gx, 2026-11-10: plan `issue: 1323` parked `defect: #1323: …` and sat
# 31h a plain PARKED row. Only its own plan names the issue, so RESUME never
# comes: an invalid block the orchestrator asks about, never a park.
dfplan own-31 31
dfpush 3 "own-31 serves #31"
dfpark park-own31 own-31 'defect: #31: not reproduced on the base; needs a red under load' 2
# Quoted next:, the plan's `issue: #33` against `defect: #33`.
dfplan own-33 '#33'
dfpush 3 "own-33 serves #33"
dfpark park-own33 own-33 '"defect: #33: cannot reproduce"' 2
# A plan naming another issue, parked on #31: a real park, unchanged.
dfplan other-31 34
dfpush 3 "other-31 serves #34"
dfpark park-other31 other-31 'defect: #31: the build breaks' 2
out="$(dfx)"
expect "a defect: on the plan's own issue: INVALID BLOCK?, naming why" \
  "INVALID BLOCK? defect: #31 is this plan's own issue" "$(dfrow own-31)"
refute "and never PARKED" "PARKED" "$(dfrow own-31)"
refute "nor the human's" "BLOCKED: the human's" "$(dfrow own-31)"
refute "nor listed under the verdict as parked" "PARKED #31 own-31" "$out"
expect "quoted next:, issue: spelled #33: INVALID BLOCK? too" \
  "INVALID BLOCK? defect: #33 is this plan's own issue" "$(dfrow own-33)"
expect "a plan on another issue parked on #31: still PARKED" \
  "PARKED #31" "$(dfrow other-31)"
refute "and valid" "INVALID BLOCK?" "$(dfrow other-31)"
dfana() { ( cd "$dfwork" && JOHARNESS_CONF="$dfconf" ANALYSIS_FETCH=0 ./joharness.sh analysis "$1" 2>&1 ); }
out="$(dfana park-own31)"
expect "analysis reads a park on the plan's own issue as INVALID BLOCK?" \
  "condition : INVALID BLOCK? — defect: names this plan's own issue" "$out"
refute "and not as PARKED" "condition : PARKED" "$out"
expect "analysis still reads a park on another issue as PARKED" \
  "condition : PARKED #31" "$(dfana park-other31)"
out="$(dfx)"
expect "self-parks are counted apart from the human's blocks" \
  "2 manager(s) parked defect: on their own plan's issue: INVALID BLOCK?" "$out"
refute "and never reported as the human's" "manager(s) blocked: report to the human" "$out"
# A self-park keeps its scope held: the orchestrator asks it to do the work.
dfplan ovl-31 none src/own-31
dfpush 1 "a plan on own-31's scope"
out="$(dfx)"
expect "a plan overlapping a self-park is held" "HOLD — overlaps own-31 on src/own-31" "$out"
refute "never spawned as if the block were the human's" "own-31 is BLOCKED on a human" "$out"
git -C "$dfwork" rm -q docs/plans/ovl-31.md
dfpush 1 "drop ovl-31"
# The branch editing its copy of the plan to `issue: none` cannot hide it:
# the base's plan still names #31.
git -C "$dfwork" checkout -q park-own31
sed -i 's/^issue: 31$/issue: none/' "${dfwork}/docs/plans/own-31.md"
dfcommit 1 "own-31 drops its issue on the branch"
git -C "$dfwork" push -q origin park-own31
git -C "$dfwork" checkout -q main
out="$(dfx)"
expect "a branch editing its plan's issue: away is still INVALID BLOCK?" \
  "INVALID BLOCK? defect: #31 is this plan's own issue" "$(dfrow own-31)"
# `issue: 043` is lint's to red; here it is still issue 43.
dfplan own-43 043
dfpush 3 "own-43 serves 043"
dfpark park-own43 own-43 'defect: #43: cannot reproduce' 2
out="$(dfx)"
expect "issue: 043 against defect: #43: INVALID BLOCK?" \
  "INVALID BLOCK? defect: #43 is this plan's own issue" "$(dfrow own-43)"
# A plan's issue: list: any number on it is its own.
dfplan own-list '70, 71'
dfpush 3 "own-list serves 70, 71"
dfpark park-ownlist own-list 'defect: #71: cannot reproduce' 2
out="$(dfx)"
expect "issue: 70, 71 against defect: #71: INVALID BLOCK?" \
  "INVALID BLOCK? defect: #71 is this plan's own issue" "$(dfrow own-list)"

# --- a red-base hold: the rows it holds and the fix it passes --------------
# Its own repo again. Every pass reads with RECHECK off: the base moves under
# the parks here, and a RECHECK row is not what these cases ask.
dfwork="${TMP}/hpwork"
dforigin="${TMP}/hporigin.git"
git init -q --bare "$dforigin"
git init -q "$dfwork"
git -C "$dfwork" symbolic-ref HEAD refs/heads/main
mkdir -p "${dfwork}/docs/plans" "${dfwork}/docs/handover" "${dfwork}/docs/research" \
  "${dfwork}/docs/product" "${dfwork}/.agents/harness" "${dfwork}/.agents/env/none"
cp "${ROOT}/joharness.sh" "${dfwork}/joharness.sh"
cp "${ROOT}/.agents/harness/queue-context.sh" \
   "${ROOT}/.agents/harness/handover-context.sh" "${dfwork}/.agents/harness/"
printf '# none\n' >"${dfwork}/.agents/env/none/AGENTS.md"
dfconf="${dfwork}/joharness.conf"
printf 'JOHARNESS_ENV=none\n' >"$dfconf"
dfcommit 200 "base"
git -C "$dfwork" remote add origin "$dforigin"
git -C "$dfwork" push -qu origin main
hpx() { dfx env JOHARNESS_DEFECT_RECHECK_HOURS=0; }
# <branch> <stem> <hours>: a manager in flight on <stem>, not parked.
hpclaim() {
  git -C "$dfwork" checkout -qb "$1" origin/main
  mkdir -p "${dfwork}/docs/handover"
  printf -- '---\nworkstream: %s\nstatus: in-progress\nbranch: %s\nplan: %s\nsession: https://example.invalid/session_%s\nagent: sonnet\nupdated: 2026-01-02\nnext: Build it\n---\n\n## Goal\nFixture.\n' \
    "$2" "$1" "$2" "$2" >"${dfwork}/docs/handover/${2}.md"
  dfcommit "$3" "claim $2"
  git -C "$dfwork" push -qu origin "$1"
  git -C "$dfwork" checkout -q main
}
hpdrop() {
  git -C "$dfwork" push -q origin --delete "$1"
  git -C "$dfwork" branch -qD "$1"
  git -C "$dfwork" update-ref -d "refs/remotes/origin/$1"
}
dfplan hp-a none; dfplan hp-b none; dfplan hp-free none
printf -- '---\nresearch: hp-q\nurgency: normal\nagent: opus\neffort: high\ngraduates: .agents/docs/caveman.md\n---\n\n## Question\nFixture.\n' \
  >"${dfwork}/docs/research/hp-q.md"
printf -- '---\nrequirement: hp-req\npriority: normal\n---\n\n## Goal\nFixture.\n\n## Satisfied when\n\n- something observable.\n' \
  >"${dfwork}/docs/product/hp-req.md"
dfpush 4 "hp-a, hp-b, hp-free, a question, a requirement"
dfpark hp-park-a hp-a 'defect: #51: the base is red' 2
dfpark hp-park-b hp-b 'defect: #51: the base is red too' 2
out="$(hpx)"
expect "a held research row" \
  "docs/research/hp-q.md (agent: opus)  HOLD — red base: #51 (2 parked), its fix not retired" "$out"
expect "a held requirement: no planning manager" \
  "docs/product/hp-req.md  HOLD — red base: #51 (2 parked), its fix not retired: spawn its planning manager once it retires" "$out"
expect "both count as held" "verdict   : DEFECT-BOUND — 3 item(s) held" "$out"
git -C "$dfwork" rm -q docs/research/hp-q.md docs/product/hp-req.md
dfpush 1 "drop the question and the requirement"
# A CORE ONLY fix is still the fix: it spawns, in the CORE ONLY list.
dfplan fix51 51 joharness.conf
dfpush 1 "fix51, core only"
out="$(hpx)"
expect "a CORE ONLY fix spawns" "CORE ONLY — build it" \
  "$(printf '%s\n' "$out" | grep '^  docs/plans/fix51.md (agent: sonnet)')"
expect "while the rest stays held" \
  "docs/plans/hp-free.md (agent: sonnet)  HOLD — red base: #51 (2 parked)" "$out"
expect "and it is the one free item" "verdict   : NOT DRAINED — 1 free item(s) now" "$out"
# A fix behind an open needs: on a held row is not free: the hold stands, and
# STUCK tells the human in time (orchestrated.md, The one stop).
sed -i 's/^issue: 51$/issue: 51\nneeds: hp-free/; s/^scope: joharness.conf$/scope: src\/fix51/' \
  "${dfwork}/docs/plans/fix51.md"
dfpush 1 "fix51 needs hp-free"
out="$(hpx)"
refute "a fix behind an open needs: does not spawn" "docs/plans/fix51.md (agent:" "$out"
expect "and the hold stands" "verdict   : DEFECT-BOUND — 1 item(s) held" "$out"
sed -i '/^needs: hp-free$/d' "${dfwork}/docs/plans/fix51.md"
dfpush 1 "fix51 needs nothing"
# A claimed fix: its manager is in flight, every other row stays held.
hpclaim hp-fixer fix51 1
out="$(hpx)"
refute "a claimed fix is not offered again" "docs/plans/fix51.md (agent:" "$out"
expect "the other rows stay held while it builds" \
  "verdict   : DEFECT-BOUND — 1 item(s) held: red base, #51 (2 parked), its fix not retired: spawn no manager; 1 manager(s) in flight" "$out"
hpdrop hp-fixer
# The fix itself overlap-held (its scope is a parked item's): the verdict is
# the overlap's, and one line says the red base waits on it.
sed -i 's/^scope: src\/fix51$/scope: src\/hp-a/' "${dfwork}/docs/plans/fix51.md"
dfpush 1 "fix51 on hp-a's scope"
out="$(hpx)"
expect "a fix held by an overlap keeps the red base in view" \
  "red base (#51 (2 parked)) waits on its own fix, itself held: docs/plans/fix51.md (overlap HOLD)" "$out"
sed -i 's/^scope: src\/hp-a$/scope: src\/fix51/' "${dfwork}/docs/plans/fix51.md"
dfpush 1 "fix51 back on its own scope"
out="$(hpx)"
refute "a free fix: no such line" "waits on its own fix" "$out"
# The fix in a wave behind a row the red base holds: that row never spawns
# while the hold stands, so the fix does not wait for it.
sed -i 's/^scope: src\/fix51$/scope: src\/hp-free/' "${dfwork}/docs/plans/fix51.md"
dfpush 1 "fix51 on hp-free's scope"
out="$(hpx)"
expect "a fix never waits on a row the red base holds" \
  "its wave waits only on rows the red base holds: the fix spawns first" "$(printf '%s\n' "$out" | grep '^  docs/plans/fix51.md')"
refute "no WAIT on its row" "WAIT" "$(printf '%s\n' "$out" | grep '^  docs/plans/fix51.md')"
expect "it is the one free item" "verdict   : NOT DRAINED — 1 free item(s) now" "$out"
# Two fixes, three waves: the wave note names the first conflict its wave
# hit (hp-free), never fix51c's own (fix51). The earlier fix spawns, the
# later one waits for it, never both.
sed -i 's/^scope: src\/hp-free$/scope: src\/hp-free\/x/' "${dfwork}/docs/plans/fix51.md"
dfplan fix51c 51 src/hp-free/x/y
dfpush 1 "fix51 and fix51c, nested under hp-free"
out="$(hpx)"
expect "the earlier fix spawns" "its wave waits only on rows the red base holds: the fix spawns first" \
  "$(printf '%s\n' "$out" | grep '^  docs/plans/fix51.md')"
expect "the later fix waits for it" "WAIT — overlaps an earlier-wave fix under the red-base hold" \
  "$(printf '%s\n' "$out" | grep '^  docs/plans/fix51c.md')"
expect "one spawn, not two" "verdict   : NOT DRAINED — 1 free item(s) now" "$out"
git -C "$dfwork" rm -q docs/plans/fix51c.md
sed -i 's/^scope: src\/hp-free\/x$/scope: src\/hp-free/' "${dfwork}/docs/plans/fix51.md"
dfpush 1 "drop fix51c"
sed -i 's/^scope: src\/hp-free$/scope: src\/fix51/' "${dfwork}/docs/plans/fix51.md"
dfpush 1 "fix51 back on its own scope"
# A fix of a one-park issue (#52) beside the red base (#51): a fix like
# the base's own, ordered among the fixes by wave, but its being held is
# never "the red base waits on its own fix".
dfplan hp-c none
dfpush 1 "hp-c"
dfpark hp-park-c hp-c 'defect: #52: also red on the base' 2
dfplan fix52 52 src/hp-c
dfpush 1 "fix52 on hp-c's scope"
out="$(hpx)"
expect "a one-park fix held by an overlap is that overlap's" \
  "HOLD — overlaps" "$(printf '%s\n' "$out" | grep '^  docs/plans/fix52.md')"
refute "and the red base is not said to wait on it" "waits on its own fix" "$out"
sed -i 's/^scope: src\/fix51$/scope: src\/hp-free\/x\/y/' "${dfwork}/docs/plans/fix51.md"
sed -i 's/^scope: src\/hp-c$/scope: src\/hp-free\/x/' "${dfwork}/docs/plans/fix52.md"
dfpush 1 "fix51 and fix52 overlap under hp-free"
out="$(hpx)"
refute "the earlier-wave fix does not wait" "WAIT" \
  "$(printf '%s\n' "$out" | grep '^  docs/plans/fix51.md')"
expect "the later-wave fix waits for it" "WAIT — overlaps an earlier-wave fix under the red-base hold" \
  "$(printf '%s\n' "$out" | grep '^  docs/plans/fix52.md')"
expect "one spawn, not two" "verdict   : NOT DRAINED — 1 free item(s) now" "$out"
git -C "$dfwork" rm -q docs/plans/fix52.md docs/plans/hp-c.md
sed -i 's/^scope: src\/hp-free\/x\/y$/scope: src\/fix51/' "${dfwork}/docs/plans/fix51.md"
dfpush 1 "drop fix52, hp-c; fix51 back on its own scope"
hpdrop hp-park-c
# The fix retires while a clerk branch carries a second plan naming #51: a
# plan leaves the base unbuilt too, so the hold stands until the second
# retires (orchestrated.md, The one stop); the parks wait the same.
git -C "$dfwork" checkout -qb hp-clerk main
dfplan fix51b 51
dfcommit 0 "a second plan naming #51"
git -C "$dfwork" push -qu origin hp-clerk
git -C "$dfwork" checkout -q main
git -C "$dfwork" rm -q docs/plans/fix51.md
dfpush 0 "retire fix51"
out="$(hpx)"
expect "one plan retired, a second open: the hold stands" \
  "docs/plans/hp-free.md (agent: sonnet)  HOLD — red base: #51 (2 parked)" "$out"
refute "and the parks wait for the second plan" "PARKED #51 RESUME" "$out"
hpdrop hp-clerk
# On the base, the second plan is the fix: it spawns, the rest stays held.
dfplan fix51b 51
dfpush 0 "fix51b on the base"
out="$(hpx)"
expect "the second plan spawns as the fix" "  docs/plans/fix51b.md (agent: sonnet)" "$out"
expect "while the rest stays held" \
  "docs/plans/hp-free.md (agent: sonnet)  HOLD — red base: #51 (2 parked)" "$out"
# It retires, no plan names #51: RESUME, and the hold lifts.
git -C "$dfwork" rm -q docs/plans/fix51b.md
dfpush 0 "retire fix51b"
out="$(hpx)"
expect "the last plan retired: the parks resume" "PARKED #51 RESUME" "$out"
refute "and the hold lifts" "red base" "$out"

# --- a park holds its scope only while a plan names its issue ---------------
# Nothing fixes an issue no plan names: holding the park's scope then only
# starves the overlap (plan park-holds-only-on-pr). Once a plan names it, on
# the base or a live branch, the park holds again; an unreadable scan holds.
dfplan own-p none src/own-p
dfplan over-p none src/own-p
dfpush 2 "own-p and over-p"
dfpark park-p own-p 'defect: #111: the loader breaks' 1
# over-p's spawn row alone.
overp_row() { printf '%s\n' "$1" | grep '^  docs/plans/over-p.md'; }
out="$(hpx)"
expect "a park on an unplanned issue releases its scope" \
  "overlaps own-p on src/own-p (claimed on park-p) — that branch is BLOCKED on a human: spawn" "$(overp_row "$out")"
refute "and the overlap is not held" "HOLD" "$(overp_row "$out")"
expect "its verdict line says the scope is released" \
  "            PARKED #111 own-p (park-p): no plan names #111 yet, scope released, report only" "$out"
expect "and its row too" "PARKED #111: a defect's, holds no slot, parked " "$out"
expect "naming the release" "ago: no plan names #111 yet — scope released" "$out"
# A plan naming #111 on a live branch: a fix is coming, the park holds.
git -C "$dfwork" checkout -qb fixer-111 main
dfplan fix111 111 src/fix111
dfcommit 0 "a plan naming #111"
git -C "$dfwork" push -qu origin fixer-111
git -C "$dfwork" checkout -q main
out="$(hpx)"
expect "a live branch plan naming the issue holds the scope again" \
  "HOLD — overlaps own-p on src/own-p (claimed on park-p)" "$(overp_row "$out")"
expect "and the park reads as waiting for the fix" \
  "            PARKED #111 own-p (park-p): waits for the fix, report only" "$out"
hpdrop fixer-111
# The same plan on the base.
dfplan fix111 111 src/fix111
dfpush 0 "fix111 on the base"
out="$(hpx)"
expect "a base plan naming the issue holds the scope again" \
  "HOLD — overlaps own-p on src/own-p (claimed on park-p)" "$(overp_row "$out")"
refute "and nothing says it is released" "scope released" "$out"
# Unnamed in place, not deleted: a delete of a plan naming #111 is a retire
# (RESUME), which is not this case.
sed -i 's/^issue: 111$/issue: none/' "${dfwork}/docs/plans/fix111.md"
dfpush 0 "fix111 no longer names #111"
out="$(hpx)"
expect "no plan names it again: released again" \
  "            PARKED #111 own-p (park-p): no plan names #111 yet, scope released, report only" "$out"
# Fail closed: the base's plan scan fails (git grep exits 2) — not named is
# unproven, so the park holds.
dfbin="${TMP}/dfgitfail"
mkdir -p "$dfbin"
dfgit="$(command -v git)"
# shellcheck disable=SC2016 # the $a and $@ are the stub's own, unexpanded here
printf '#!/bin/sh\nfor a; do [ "$a" = grep ] && exit 2; done\nexec "%s" "$@"\n' "$dfgit" >"${dfbin}/git"
chmod +x "${dfbin}/git"
out="$(dfx env JOHARNESS_DEFECT_RECHECK_HOURS=0 PATH="${dfbin}:${PATH}")"
expect "an unreadable plan scan holds the scope (fails closed)" \
  "HOLD — overlaps own-p on src/own-p (claimed on park-p)" "$(overp_row "$out")"
refute "and never says it is released" "scope released" "$out"
out="$(hpx)"
expect "readable again: released again" \
  "            PARKED #111 own-p (park-p): no plan names #111 yet, scope released, report only" "$out"
# Fail closed on a live row too: its plan file cannot be read (cat-file
# fails) — whether it names #111 is unproven, so the park holds.
git -C "$dfwork" checkout -qb other-111 main
dfplan side111 none src/side111
dfcommit 0 "a live plan naming no issue"
git -C "$dfwork" push -qu origin other-111
git -C "$dfwork" checkout -q main
out="$(hpx)"
expect "a readable live plan not naming #111: released" \
  "            PARKED #111 own-p (park-p): no plan names #111 yet, scope released, report only" "$out"
# shellcheck disable=SC2016 # the $a and $@ are the stub's own, unexpanded here
printf '#!/bin/sh\nfor a; do [ "$a" = refs/remotes/origin/other-111:docs/plans/side111.md ] && [ "$1" = -C ] && [ "$3" = cat-file ] && exit 1; done\nexec "%s" "$@"\n' "$dfgit" >"${dfbin}/git"
out="$(dfx env JOHARNESS_DEFECT_RECHECK_HOURS=0 PATH="${dfbin}:${PATH}")"
expect "an unreadable live plan holds the scope (fails closed)" \
  "HOLD — overlaps own-p on src/own-p (claimed on park-p)" "$(overp_row "$out")"
refute "and never says it is released" "scope released" "$out"
hpdrop other-111
hpdrop park-p
git -C "$dfwork" rm -q docs/plans/own-p.md docs/plans/over-p.md docs/plans/fix111.md
dfpush 0 "drop own-p, over-p and fix111"
# --- a STARVED block under JOHARNESS_STARVED_RESUMES resumes, unasked --------
# manager.md §4: green, drafted, the base only outran finish. dispatch counts
# the blocks from the branch's history, never from the number next: carries.
# <file stem> <branch> <status> <next:> [drafted]: the workstream file whole.
dfws() {
  { printf -- '---\nworkstream: %s\nstatus: %s\nbranch: %s\nplan: %s\n' "$1" "$3" "$2" "$1"
    printf 'session: https://example.invalid/session_%s\nagent: sonnet\nupdated: 2026-01-02\nnext: %s\n' "$1" "$4"
    [ -z "${5:-}" ] || printf 'drafted: %s\n' "$5"
    printf -- '---\n\n## Goal\nFixture.\n'
  } >"${dfwork}/docs/handover/${1}.md"
}
dfstarvetext='conflict: base outran finish: resume 1/2: 3 green runs outrun (behind 4,5,6); human: hold merges until this one lands, or merge it as-is 6 behind, or raise JOHARNESS_CATCHUP_COMMITS'
# <branch> <own plan> <hours ago, last block> <blocks> <pr>: claim, then
# <blocks> STARVED blocks, the orchestrator resuming each but the last. Every
# block's next: says `resume 1/2`: the count is git's.
dfstarve() {
  local i h
  git -C "$dfwork" checkout -qb "$1" origin/main
  mkdir -p "${dfwork}/docs/handover"
  dfws "$2" "$1" in-progress 'Build it'
  dfcommit "$(($3 + $4 * 2 + 1))" "claim $2"
  for ((i = 1; i <= $4; i++)); do
    h=$(($3 + ($4 - i) * 2))
    dfws "$2" "$1" blocked "$dfstarvetext" "$5"
    dfcommit "$h" "park $2 STARVED $i"
    if [ "$i" -lt "$4" ]; then
      dfws "$2" "$1" in-progress 'Resume: base moved past the STARVED block; merge origin/main, finish, merge'
      dfcommit "$((h - 1))" "Orchestrator resumes a parked item"
    fi
  done
  git -C "$dfwork" push -qu origin "$1"
  git -C "$dfwork" checkout -q main
}
dfplan own-s none; dfplan own-t none; dfplan own-q none; dfplan own-r none
dfplan own-u none
dfpush 0 "own-s, own-t, own-q, own-r, own-u"
# Blocks 2 hours old: the base (0 hours) moved past them. own-t blocks an
# hour from now: no base commit is newer.
dfstarve park-s own-s 2 1 901
dfstarve park-t own-t -1 1 902
dfstarve park-q own-q 2 3 903
dfstarve park-r own-r 2 2 904
dfstarve park-u own-u 2 3 ''   # past the bound, no drafted:
out="$(dfx)"
expect "STARVED under the bound, base moved: offered as a RESUME, no human" \
  "PARKED #901 RESUME — STARVED, the base moved past the block (resume 1/2, JOHARNESS_STARVED_RESUMES)" "$out"
expect "and listed under the verdict" \
  "            PARKED #901 RESUME own-s (park-s): STARVED resume 1/2, the base moved, resume it this pass" "$out"
expect "the second STARVED block is still under the bound: resume 2/2" \
  "PARKED #904 RESUME — STARVED, the base moved past the block (resume 2/2" "$out"
refute "STARVED under the bound, base unmoved: not offered" "PARKED #902 RESUME" "$out"
expect "and it waits, not the human's" \
  "            PARKED #902 STARVED own-t (park-t): resume 1/2, waits for the base to move" "$out"
if grep -q 'BLOCKED: the human'"'"'s' <<<"$(grep '^  docs/plans/own-q.md' <<<"$out")" &&
   ! grep -q 'PARKED #903' <<<"$out"; then
  pass "STARVED past the bound (3 blocks, next: says 1/2): the human's, git counts"
else
  fail "STARVED past the bound (3 blocks, next: says 1/2): the human's, git counts"; indent "$(printf '%s\n' "$out")"; printf '\n'
fi
expect "and flagged: no question was posted" \
  "STARVED UNASKED: resume form past JOHARNESS_STARVED_RESUMES" \
  "$(grep '^  docs/plans/own-q.md' <<<"$out")"
out="$(dfx env JOHARNESS_STARVED_RESUMES=0)"
refute "JOHARNESS_STARVED_RESUMES=0: never offered" "PARKED #901 RESUME" "$out"
# The at-bound form asks the human: no `resume <k>/<max>` in next:, never offered.
git -C "$dfwork" checkout -q park-s
dfws own-s park-s blocked 'conflict: base outran finish: 3 green runs outrun (behind 4,5,6); human: hold merges' 901
dfcommit 2 "park own-s, asked"
git -C "$dfwork" push -q origin park-s
git -C "$dfwork" checkout -q main
out="$(dfx)"
refute "a STARVED block that asked the human: never offered" "PARKED #901 RESUME" "$out"

# --- a human's block with no GitHub item for its question: UNASKED --------
# <plan> <next:> [<frontmatter line>]: claim and block in one, two hours old.
dfask() {
  git -C "$dfwork" checkout -qb "park-$1" origin/main
  mkdir -p "${dfwork}/docs/handover"
  { printf -- '---\nworkstream: %s\nstatus: blocked\nbranch: park-%s\nplan: %s\n' "$1" "$1" "$1"
    printf 'session: https://example.invalid/session_%s\nagent: sonnet\nupdated: 2026-01-02\nnext: %s\n' "$1" "$2"
    [ -z "${3:-}" ] || printf '%s\n' "$3"
    printf -- '---\n\n## Goal\nFixture.\n'
  } >"${dfwork}/docs/handover/${1}.md"
  dfcommit 2 "block $1"
  git -C "$dfwork" push -qu origin "park-$1"
  git -C "$dfwork" checkout -q main
}
dfunasked="UNASKED: no GitHub item carries this question — ask it to post manager-reference.md § Question, order nothing"
for s in bare noned quoted money creds hw conf core has-pr has-draft waits edge gh stall resp word freeze asked askedq half midmark option; do
  dfplan "una-$s" none
done
dfplan una-has-plan 71
dfpush 3 "una plans"
dfask una-bare 'product: which of two?'
dfask una-noned 'interface: which name?' "$(printf 'issue: none\npr: none')"
dfask una-quoted '"product: which of two?"'
dfask una-money 'money: a paid runner?'
dfask una-creds 'credentials: the token expired'
dfask una-hw 'hardware: needs a gpu'
dfask una-conf 'conflict: both rewrote it'
dfask una-core 'core path: raise the knob?'
dfask una-has-pr 'product: which of two?' 'pr: 73'
dfask una-has-draft 'product: which of two?' 'drafted: 74'
dfask una-has-plan 'product: which of two?' 'issue: none'
dfask una-waits 'core path: waiting on #75: merge it?'
dfask una-edge 'product: waits on plans una-bare'
dfask una-gh 'github: MCP lost before PR: 403'
dfask una-stall 'stalled: could not stop it'
dfask una-resp 'respawns: respawned 3 times'
dfask una-word 'which of two?'
dfask una-freeze 'product: human-review label on PR #78: remove it so this merges? (draft call failed)'
# The question sits on a defect: issue it filed; an item opened, no comment yet.
dfask una-asked 'product: which way for #76? [asked 76]'
dfask una-askedq '"product: which of two? [asked 72]"' 'issue: 72'
dfask una-half 'product: which of two?' 'issue: 77'
dfask una-midmark 'product: is [asked 5] a good mark?'
dfask una-option 'product: option 1: waits on plans a, or build now?'
out="$(dfx)"
for s in bare noned quoted money creds hw conf core half midmark option; do
  expect "una-${s}: no item for the question: UNASKED" "$dfunasked" "$(dfrow "una-$s")"
done
for s in has-pr has-draft has-plan waits edge gh stall resp word freeze asked askedq; do
  expect "una-${s}: still the human's" "BLOCKED: the human's" "$(dfrow "una-$s")"
  refute "una-${s}: never UNASKED" "UNASKED: no GitHub item" "$(dfrow "una-$s")"
done
refute "a STARVED UNASKED row carries one flag, not both" "UNASKED: no GitHub item" "$(dfrow own-q)"
expect "with no drafted: too, the row is STARVED UNASKED" "STARVED UNASKED" "$(dfrow own-u)"
refute "and not UNASKED as well (the guard, not drafted:, keeps it off)" "UNASKED: no GitHub item" "$(dfrow own-u)"

# --- a product: or interface: question whose files the base changed --------
# Its own scratch repo: the slots line is asserted, and no other claim may
# take one. Every change lands by a --no-ff merge, the first after the
# claims' base: a walk with a pathspec drops that one, but only when the
# claim's tip is newer than the merge, as q-one's and q-late's are.
dfwork="${TMP}/qrwork"; dforigin="${TMP}/qrorigin.git"; dfconf="${dfwork}/joharness.conf"
if ! dfout="$(dfsetup 2>&1)"; then
  fail "question recheck fixture setup broke; its cases are skipped"
  printf '%s\n' "$dfout"
  return 0
fi
# <branch> <own plan> <next:> <hours ago> [<rests:>]: claim, then block.
qrask() {
  git -C "$dfwork" checkout -qb "$1" origin/main
  mkdir -p "${dfwork}/docs/handover"
  qrwrite "$2" "$1" in-progress "Build it"
  dfcommit "$(($4 + 1))" "claim $2"
  qrwrite "$2" "$1" blocked "$3" "${5-}"
  dfcommit "$4" "block $2"
  git -C "$dfwork" push -qu origin "$1"
  git -C "$dfwork" checkout -q main
}
# <plan> <branch> <status> <next:> [<rests:>]: the workstream file.
qrwrite() {
  { printf -- '---\nworkstream: %s\nstatus: %s\nbranch: %s\nplan: %s\n' "$1" "$3" "$2" "$1"
    printf 'session: https://example.invalid/session_%s\nagent: sonnet\nupdated: 2026-01-02\n' "$1"
    printf 'next: %s\n' "$4"
    [ -z "${5-}" ] || printf 'rests: %s\n' "$5"
    printf -- '---\n\n## Goal\nFixture.\n'
  } >"${dfwork}/docs/handover/${1}.md"
}
# <hours ago> <branch>: merge it into the base, as a pull request lands.
qrmerge() {
  git -C "$dfwork" checkout -q main
  GIT_AUTHOR_DATE="@$((dfnow - $1 * 3600)) +0000" GIT_COMMITTER_DATE="@$((dfnow - $1 * 3600)) +0000" \
    git -C "$dfwork" merge -q --no-ff -m "Merge pull request #9 from example/$2" "$2"
  git -C "$dfwork" push -q origin main
}
qrhuman() {
  expect "$1: still the human's" "BLOCKED: the human's" "$(dfrow "$2")"
  refute "$1: no question recheck" "QUESTION RECHECK —" "$(dfrow "$2")"
}

for s in one two; do printf 'first\n' >"${dfwork}/${s}.md"; done
dfplan q-one none; dfplan q-other none
dfpush 20 "q-one, q-other, the decision files"
qrask ask-one q-one 'product: which of the two?' 4 'one.md, not-there-yet.md'
qrask ask-other q-other 'product: which of the two?' 4 'two.md'
git -C "$dfwork" checkout -qb land-one main
printf 'second\n' >>"${dfwork}/one.md"
dfcommit 5 "decide one"
qrmerge 5 land-one
qrsha="$(git -C "$dfwork" rev-parse main)"; qrsha="${qrsha:0:12}"
out="$(dfx)"
expect "a product: block whose rests: file the base changed: QUESTION RECHECK" \
  "QUESTION RECHECK — base ${qrsha} changed a file the question rests on" "$(dfrow q-one)"
refute "and that row is not the human's this pass" "BLOCKED: the human's" "$(dfrow q-one)"
expect "it takes one slot" "slots     : 3 of 4 free after 1 RECHECK row(s)" "$out"
expect "it is listed under the verdict" \
  "            QUESTION RECHECK q-one (ask-one): base ${qrsha} changed" "$out"
expect "and counted out of the human's blocks" "            1 manager(s) blocked: report to the human" "$out"
qrhuman "another file changed" q-other
out="$(dfx env JOHARNESS_PENDING_SPAWNS=4)"
expect "no slot: the recheck waits" \
  "QUESTION: base ${qrsha} changed a file the question rests on, recheck waits for a slot" "$(dfrow q-one)"
refute "no slot: no recheck row" "QUESTION RECHECK" "$out"
out="$(dfx env JOHARNESS_DEFECT_RECHECK_HOURS=5)"
qrhuman "a block younger than the knob" q-one
out="$(dfx env JOHARNESS_DEFECT_RECHECK_HOURS=0)"
qrhuman "JOHARNESS_DEFECT_RECHECK_HOURS=0" q-one
# A plan on its scope is held: the item comes back this pass.
dfplan q-over none src/q-one
dfpush 0 "a plan on q-one's scope"
out="$(dfx)"
expect "a question due a recheck keeps its scope held" \
  "q-over.md (agent: sonnet)  HOLD — overlaps q-one" "$out"
git -C "$dfwork" rm -q docs/plans/q-over.md
dfpush 0 "drop q-over"
for b in ask-one ask-other; do
  git -C "$dfwork" push -q origin --delete "$b"; git -C "$dfwork" branch -qD "$b"
done
git -C "$dfwork" rm -q docs/plans/q-one.md docs/plans/q-other.md

mkdir -p "${dfwork}/dir" "${dfwork}/docs/plans"
for s in ruled moved same turned dir/in é; do printf 'first\n%s\n' "$s" >"${dfwork}/${s}.md"; done
qrreasons='money credentials hardware core-path github respawns conflict stalled'
for s in iface moved has absent none dir dots eleven ten late freeze freezeq third pulled cut accent renamed turned second forge same \
  rel dep $qrreasons; do
  dfplan "q-${s}" none
done
dfpush 20 "question plans and files"
qrask ask-iface q-iface '"interface: which signature?"' 4 '"ruled.md"'
qrask ask-moved q-moved 'product: which?' 4 'moved.md'
qrask ask-absent q-absent 'product: which?' 4
qrask ask-none q-none 'product: which?' 4 none
qrask ask-dir q-dir 'product: which?' 4 'dir, dir/'
qrask ask-turned q-turned 'product: which?' 4 'turned.md'
qrask ask-accent q-accent 'product: which?' 4 'é.md'
qrask ask-dots q-dots 'product: which?' 4 'dir/../ruled.md'
qrask ask-eleven q-eleven 'product: which?' 4 'ruled.md, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11'
qrask ask-ten q-ten 'product: which?' 4 'ruled.md, 2, 3, 4, 5, 6, 7, 8, 9, 10'
# The base's change is 3 hours old: this one blocked after it, unseen.
qrask ask-late q-late 'product: which?' 2 'ruled.md'
qrask ask-freeze q-freeze 'product: human-review label on PR #7: remove it so this merges?' 4 'ruled.md'
qrask ask-freezeq q-freezeq '"product: human-review label on PR #7: remove it so this merges?"' 4 'ruled.md'
qrask ask-forge q-forge 'product: which?' 4 'QUESTION RECHECK — base, \n  QUESTION RECHECK, two.md'
qrask ask-same q-same 'product: which?' 4 'same.md'
qrask ask-rel q-rel 'product: q-dep has not landed' 4 'docs/plans/q-rel.md'
for s in $qrreasons; do
  qrask "ask-${s}" "q-${s}" "${s/core-path/core path}: something" 4 'ruled.md'
done
# <plan> <n>: <n> rechecks in the branch's history, then blocked again.
qrrepeat() {
  local i
  qrask "ask-$1" "q-$1" 'product: which?' 9 'ruled.md'
  git -C "$dfwork" checkout -q "ask-$1"
  for ((i = 1; i <= $2; i++)); do
    qrwrite "q-$1" "ask-$1" in-progress 'Recheck: base 0123456789ab changed a file your question rests on; merge origin/main'
    dfcommit "$((9 - 2 * i + 1))" "Orchestrator rechecks a parked question"
    qrwrite "q-$1" "ask-$1" blocked 'product: which?' 'ruled.md'
    dfcommit "$((9 - 2 * i))" "block q-$1 again"
  done
  git -C "$dfwork" push -q origin "ask-$1"
  git -C "$dfwork" checkout -q main
}
qrrepeat second 1
qrrepeat third 2
qrrepeat cut 2
# Two rechecks each pulled into the manager's clone by a merge: on the
# merge's second parent, where a first-parent walk of plain commits never looks.
# The first merge keeps the manager's own workstream file, so git's default
# history would drop the recheck's side of it.
qrask ask-pulled q-pulled 'product: which?' 9 'ruled.md'
for i in 1 2; do
  if [ "$i" = 1 ]; then qrway=ours; else qrway=ort; fi
  git -C "$dfwork" checkout -qb "remote-${i}" ask-pulled
  qrwrite q-pulled ask-pulled in-progress 'Recheck: base 0123456789ab changed a file your question rests on; merge origin/main'
  dfcommit "$((9 - 2 * i + 1))" "Orchestrator rechecks a parked question"
  git -C "$dfwork" checkout -q ask-pulled
  printf '%s\n' "$i" >"${dfwork}/local-${i}.txt"
  dfcommit "$((9 - 2 * i + 1))" "the manager's own commit ${i}"
  GIT_AUTHOR_DATE="@$((dfnow - (9 - 2 * i) * 3600)) +0000" \
    GIT_COMMITTER_DATE="@$((dfnow - (9 - 2 * i) * 3600)) +0000" \
    git -C "$dfwork" merge -q --no-ff -s "$qrway" -m "Merge remote-tracking branch ${i}" "remote-${i}"
  qrwrite q-pulled ask-pulled blocked 'product: which?' 'ruled.md'
  # After the ours merge the file still says blocked: nothing to commit.
  if [ "$i" = 2 ]; then dfcommit "$((9 - 2 * i))" "block q-pulled again"; fi
done
git -C "$dfwork" push -q origin ask-pulled
git -C "$dfwork" checkout -q main
# The workstream file renamed after its two: still this branch's two.
qrrepeat renamed 2
git -C "$dfwork" checkout -q ask-renamed
git -C "$dfwork" mv docs/handover/q-renamed.md docs/handover/q-renamed-b.md
dfcommit 4 "rename the workstream file"
git -C "$dfwork" push -q origin ask-renamed
git -C "$dfwork" checkout -q main
git -C "$dfwork" checkout -qb land-side main
printf 'side\n' >"${dfwork}/side.md"
# same.md changed and put back inside one pull request: the base's first
# parent never saw it change.
printf 'tried\n' >>"${dfwork}/same.md"
dfcommit 3 "an unrelated change, and same.md"
git -C "$dfwork" checkout -q HEAD~1 -- same.md
dfcommit 3 "same.md put back"
git -C "$dfwork" checkout -qb land-two main
printf 'second\n' >>"${dfwork}/ruled.md"
printf 'second\n' >>"${dfwork}/dir/in.md"
printf 'second\n' >>"${dfwork}/é.md"
git -C "$dfwork" mv moved.md moved-away.md
git -C "$dfwork" rm -q turned.md; mkdir -p "${dfwork}/turned.md"
printf 'in\n' >"${dfwork}/turned.md/in"
sed -i 's/^effort: high$/effort: high\nneeds: q-dep/' "${dfwork}/docs/plans/q-rel.md"
dfcommit 3 "the ruling"
qrmerge 3 land-two
qrtwo="$(git -C "$dfwork" rev-parse main)"
qrmerge 3 land-side
# This one merged the base in before it blocked: it has seen the change.
git -C "$dfwork" checkout -qb ask-has "${qrtwo}^1"
mkdir -p "${dfwork}/docs/handover"
qrwrite q-has ask-has in-progress 'Build it'
dfcommit 5 "claim q-has"
git -C "$dfwork" merge -q --no-ff -m "Merge origin/main" main
qrwrite q-has ask-has blocked 'product: which?' 'ruled.md'
dfcommit 2 "block q-has"
git -C "$dfwork" push -qu origin ask-has
git -C "$dfwork" checkout -q main

out="$(dfx env JOHARNESS_MAX_MANAGERS=40)"
for s in 'iface|an interface: block, both fields quoted' 'moved|a rests: file moved away on the base' \
  'accent|a rests: file named in no plain ASCII' \
  'late|a change dated before the block that the branch lacks' 'ten|ten files' \
  'second|one earlier recheck'; do
  expect "${s#*|}: QUESTION RECHECK" "QUESTION RECHECK — base ${qrtwo:0:12} changed" "$(dfrow "q-${s%%|*}")"
done
qrhuman "the branch already contains the change" q-has
qrhuman "no rests:" q-absent
qrhuman "rests: none" q-none
qrhuman "rests: a directory" q-dir
qrhuman "rests: a file the base made a directory" q-turned
qrhuman "rests: a path with .." q-dots
qrhuman "rests: eleven files" q-eleven
qrhuman "an unchanged file" q-same
qrhuman "a human's freeze with an old rests:" q-freeze
qrhuman "a human's freeze in double quotes" q-freezeq
qrhuman "a third recheck after two" q-third
qrhuman "a third recheck after two pulled in by merges" q-pulled
qrhuman "a third recheck after two, the workstream file renamed" q-renamed
qrhuman "rests: spelling the row itself" q-forge
refute "and no rests: text is printed" "two.md" "$out"
for s in $qrreasons; do
  expect "${s}: with a changed rests: file has a row" "ask-${s}  blocked" "$(dfrow "q-${s}")"
  refute "${s}: with a changed rests: file, no question recheck" "QUESTION RECHECK" "$(dfrow "q-${s}")"
done
expect "a block RELEASE: applies to is released, not rechecked" \
  "RELEASE: the queue holds it by needs: q-dep" "$(dfrow q-rel)"
refute "and it takes no recheck" "QUESTION RECHECK" "$(dfrow q-rel)"
expect "several rechecks at once" "after 6 RECHECK row(s)" "$out"
refute "are no red base" "red base" "$out"
# A clone cut at the ruling's merge, the claims' base still reachable through
# the side merge: git diffs the cut commit against nothing, so every file,
# same.md too, reads as changed there.
qrshallow="${TMP}/qrshallow"
if dfstep "clone qrshallow" git clone -q -b main "file://${dforigin}" "$qrshallow"; then
  printf '%s\n' "$qrtwo" >"${qrshallow}/.git/shallow"
  out="$( cd "$qrshallow" && JOHARNESS_CONF="${qrshallow}/joharness.conf" DRAIN_FETCH=0 \
    DISPATCH_FETCH=0 JOHARNESS_MAX_MANAGERS=40 ./joharness.sh dispatch 2>&1 )"
  qrhuman "a shallow clone cut inside the walk" q-same
  refute "a shallow clone cut inside the walk: none at all" "QUESTION RECHECK" "$out"
else
  fail "clone qrshallow: its cases are not run"
fi
# A clone cut inside the claim's branch, the merge base still visible through
# the base merge a recheck makes: the two older rechecks are past the cut, and
# a count that cannot see them is no count.
git -C "$dfwork" checkout -q ask-cut
GIT_AUTHOR_DATE="@$((dfnow - 5 * 3600)) +0000" GIT_COMMITTER_DATE="@$((dfnow - 5 * 3600)) +0000" \
  git -C "$dfwork" merge -q --no-ff -m "Merge origin/main" main
qrcut="$(git -C "$dfwork" rev-parse HEAD^1)"
# The block itself on this side of the cut: its age must be readable.
qrwrite q-cut ask-cut in-progress 'Build it'
dfcommit 5 "q-cut goes on"
qrwrite q-cut ask-cut blocked 'product: which?' 'ruled.md'
dfcommit 4 "block q-cut again"
git -C "$dfwork" push -q origin ask-cut
git -C "$dfwork" checkout -qb land-three main
printf 'third\n' >>"${dfwork}/ruled.md"
dfcommit 2 "a second ruling"
qrmerge 2 land-three
out="$(dfx env JOHARNESS_MAX_MANAGERS=40)"
qrhuman "two rechecks, the full history" q-cut
if dfstep "clone qrcut" git clone -q -b main "file://${dforigin}" "${TMP}/qrcut"; then
  printf '%s\n' "$qrcut" >"${TMP}/qrcut/.git/shallow"
  out="$( cd "${TMP}/qrcut" && JOHARNESS_CONF="${TMP}/qrcut/joharness.conf" DRAIN_FETCH=0 \
    DISPATCH_FETCH=0 JOHARNESS_MAX_MANAGERS=40 ./joharness.sh dispatch 2>&1 )"
  qrhuman "two rechecks past a shallow clone's cut" q-cut
else
  fail "clone qrcut: its cases are not run"
fi

# --- one branch, two claims: each row reads the file claiming ITS item ------
# The hook lists the live file first, whatever its name (rank_of), so the
# blocked claim's row used to read the live one and reach nobody (#917).
git -C "$dfwork" checkout -q main
dfplan two-a none; dfplan two-b none
dfpush 3 "two-a, two-b"
# <stem> <status> <next:>
dftwo() {
  printf -- '---\nworkstream: %s\nstatus: %s\nbranch: mgr-two\nplan: %s\nsession: https://example.invalid/session_%s\nagent: sonnet\nupdated: 2026-01-02\nnext: %s\n---\n\n## Goal\nFixture.\n' \
    "$1" "$2" "$1" "$1" "$3" >"${dfwork}/docs/handover/${1}.md"
}
dfblk() { printf '%s\n' "$out" | sed -n 's/^ *\([0-9][0-9]*\) manager(s) blocked: report to the human.*/\1/p'; }
out="$(dfx env JOHARNESS_MAX_MANAGERS=40)"
dftwo_n="$(dfblk)"; dftwo_n="${dftwo_n:-0}"
# <blocked stem> <live stem>
dftwocase() {
  local got
  git -C "$dfwork" checkout -q mgr-two
  dftwo "$1" blocked 'product: which of two?'
  dftwo "$2" in-progress 'Build it'
  dfcommit 1 "$1 blocked, $2 live"
  git -C "$dfwork" push -q origin mgr-two
  git -C "$dfwork" checkout -q main
  out="$(dfx env JOHARNESS_MAX_MANAGERS=40)"
  # One assertion for both rows: the live one alone reads right without the
  # fix too.
  case "$(dfrow "$1")|$(dfrow "$2")" in
    *"docs/plans/${1}.md  mgr-two  blocked"*"|"*"docs/plans/${2}.md  mgr-two  in-progress"*)
      pass "two claims, $1 blocked: each row reads its own file" ;;
    *) fail "two claims, $1 blocked: each row reads its own file"
       indent "$(printf '%s\n%s\n' "$(dfrow "$1")" "$(dfrow "$2")")"; printf '\n' ;;
  esac
  got="$(dfblk)"
  if [ "${got:-0}" = "$((dftwo_n + 1))" ]; then
    pass "two claims, $1 blocked: counted for the human once"
  else
    fail "two claims, $1 blocked: counted for the human once (before ${dftwo_n}, now ${got:-0})"
  fi
}
git -C "$dfwork" checkout -qb mgr-two origin/main
mkdir -p "${dfwork}/docs/handover"
git -C "$dfwork" checkout -q main
dftwocase two-a two-b
dftwocase two-b two-a

# A plan name that is not UTF-8 keeps its release row under a UTF-8 locale
# (issue 1053).
dfu=$'rel-u\377'
# Its own repo: the one above ends holding every case's claims and edges.
dfwork="${TMP}/dfuwork" dforigin="${TMP}/dfuorigin.git"
dfconf="${dfwork}/joharness.conf"
dfsetup >/dev/null || fail "non-UTF-8 fixture setup"
git -C "$dfwork" checkout -q main
mkdir -p "${dfwork}/docs/plans"
if : 2>/dev/null >"${dfwork}/docs/plans/${dfu}.md"; then
  dfplan "$dfu" none; dfplan dep-u none; dfpush 8 "a plan name that is not UTF-8"
  dfpark park-rel-u "$dfu" 'product: dep-u has not landed' 4
  dfneeds "$dfu" dep-u 1
  out="$(dfx env LC_ALL=C.UTF-8 JOHARNESS_MAX_MANAGERS=40)"
  expect "a non-UTF-8 plan name under a UTF-8 locale: dispatch releases it" \
    "release   : park-rel-u  queue holds it by needs: dep-u  plan rel-u" "$out"
  out="$(cd "$dfwork" && LC_ALL=C.UTF-8 JOHARNESS_CONF="$dfconf" DRAIN_FETCH=0 \
    DISPATCH_FETCH=0 ./joharness.sh release 2>&1)"
  expect "and release lists it under queue" \
    "release   : park-rel-u  queue holds it by needs: dep-u  plan rel-u" \
    "$(sed -n '/^queue (/,/^no claim/p' <<<"$out")"
  # Red without the fix only where `awk` is gawk; mawk matches such bytes.
  out="$(cd "$dfwork" && LC_ALL=C.UTF-8 JOHARNESS_CONF="$dfconf" DRAIN_FETCH=0 \
    DISPATCH_FETCH=0 ./joharness.sh release park-rel-u 2>&1)"
  refute "and release <branch> finds it there" "not in the release report" "$out"
  expect "and writes the release" "status: abandoned" \
    "$(git -C "$dforigin" show "park-rel-u:docs/handover/${dfu}.md")"
else
  skip "a non-UTF-8 plan name keeps its release row" "the filesystem refuses the name"
fi
