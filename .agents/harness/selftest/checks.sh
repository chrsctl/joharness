# joharness.sh finish: JOHARNESS_CHECKS — one selftest topic, sourced by
# ../selftest.sh in the order that file lists.
#
# Not runnable alone and not meant to be: the runner defines the
# assertion helpers, the counters and the shared fixtures, and sourcing
# is inlining — a topic that builds state a later topic reads behaves
# exactly as it did when they shared one file.
# shellcheck shell=bash

# --- entrypoint: who answers step 7's first merge condition -----------------
# A scratch repo with a real origin, because every refusal here is a question
# about the remote tip. The runner already stubs shellcheck,
# so the `ci` these cases really do run is seconds — and it is a
# real run: what is under test is that `finish` reads its verdict, so a stub
# would test nothing.
step "joharness.sh finish: JOHARNESS_CHECKS"

kcorigin="${TMP}/checksorigin.git"
git init -q --bare "$kcorigin"
kcwork="${TMP}/checkswork"
mkdir -p "${kcwork}/.agents/harness" "${kcwork}/.agents/env/none" \
  "${kcwork}/docs/handover"
cp "${ROOT}/joharness.sh" "${kcwork}/joharness.sh"
# The suite is this script; a fixture that ran it would re-enter the suite.
printf '#!/usr/bin/env bash\nprintf "1 passed, 0 failed\\n"\nexit 0\n' >"${kcwork}/.agents/harness/selftest.sh"
chmod +x "${kcwork}/.agents/harness/selftest.sh" "${kcwork}/joharness.sh"
git init -q "$kcwork"
git -C "$kcwork" symbolic-ref HEAD refs/heads/main
commit_all "$kcwork" "scratch harness"
git -C "$kcwork" remote add origin "$kcorigin"
git -C "$kcwork" push -qu origin main 2>/dev/null

# GITHUB_ACTIONS is cleared for the same reason ci-churn clears it: on a
# runner without shellcheck cmd_ci reds for the missing tool, and every exit
# code read below would belong to the toolchain rather than to this gate.
kc_finish() {
  CLAUDE_PROJECT_DIR="$kcwork" JOHARNESS_CONF="${kcwork}/joharness.conf" \
    GITHUB_ACTIONS='' "${kcwork}/joharness.sh" finish 2>&1
}
kc_rc() {
  CLAUDE_PROJECT_DIR="$kcwork" JOHARNESS_CONF="${kcwork}/joharness.conf" \
    GITHUB_ACTIONS='' "${kcwork}/joharness.sh" finish >/dev/null 2>&1
}

git -C "$kcwork" checkout -qb kcdocs main
mkdir -p "${kcwork}/docs"
printf 'note\n' >"${kcwork}/docs/note.md"
commit_all "$kcwork" "docs only"
git -C "$kcwork" push -qu origin kcdocs 2>/dev/null

# --- the default: GitHub answers, and this command says it cannot ----------
out="$(kc_finish)"
expect "default mode names github as the answer" "checks: github." "$out"
expect "default mode says it does not read the checks itself" \
  "this command does not read them (no network, no" "$out"
expect "default mode names the way out of the wait" \
  "JOHARNESS_CHECKS=local" "$out"
refute "default mode runs nothing" "ci: pass" "$out"
if kc_rc; then
  pass "default mode is green on a branch that retires what it claimed"
else
  fail "default mode is green on a branch that retires what it claimed"
fi

# Fails closed, and says so. A typo silently read as 'local' would merge on
# checks nobody ran, which is the one misreading of this switch that loses a
# gate rather than gaining one.
out="$(JOHARNESS_CHECKS=bogus kc_finish)"
expect "an unrecognised value is named" "ignoring JOHARNESS_CHECKS='bogus'" "$out"
expect "an unrecognised value stays github" "checks: github." "$out"

# --- local: the green path -------------------------------------------------
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "local mode says there is no wait" "No wait for Actions" "$out"
expect "local mode names the head it certified" \
  "pushed, clean, 0 behind origin/main" "$out"
# The count is dated, never asserted bare: two clones of one repo, a push to
# the base branch from the other, and an unfetched `0 behind` merges over it.
expect "the behind count carries when it was taken" \
  "0 behind origin/main (" "$out"
expect "with the fetch on the count says it is current" \
  "0 behind origin/main (fetched just now)" "$out"
out2="$(HANDOVER_FETCH=0 JOHARNESS_CHECKS=local kc_finish)"
expect "with the fetch off the count says how old it is" \
  "0 behind origin/main (as of the last fetch)" "$out2"
expect "local mode runs ci" "ci: pass" "$out"
expect "a docs-only diff does not ask for verify" \
  "verify: not required" "$out"
expect "the uncovered ground is named on the green path too" \
  "Not covered here" "$out"
expect "branch protection is named" "Branch protection is untouched" "$out"
# A consumer with no declared check is red: its own suites would gate
# nothing, and no GitHub check waits (gx #797). The suites above still ran.
expect "a consumer with no check is red, naming local-check" \
  "NO CHECK     no consumer check declared (local-check)" "$out"
expect "and names where to read how to clear it" \
  "consumer-repos.md § Local checks" "$out"
refute "and nothing runs in its name" "== bash local-check" "$out"
if JOHARNESS_CHECKS=local kc_rc; then
  fail "a consumer with no local-check is a red merge"
else
  pass "a consumer with no local-check is a red merge"
fi
# The canonical repository has no consumer suites to declare: a note, green.
# Its conf sits outside the worktree so it cannot make the tree dirty, and
# is_canonical reads the conf, never the environment.
kccanon="${TMP}/checks-canonical.conf"
printf 'JOHARNESS_CANONICAL=1\n' >"$kccanon"
out="$(CLAUDE_PROJECT_DIR="$kcwork" JOHARNESS_CONF="$kccanon" GITHUB_ACTIONS='' \
  JOHARNESS_CHECKS=local "${kcwork}/joharness.sh" finish 2>&1)"
refute "the canonical repository is not red for no local-check" "NO CHECK" "$out"
expect "the canonical repository keeps the note" \
  "And no consumer check declared (local-check)" "$out"
if CLAUDE_PROJECT_DIR="$kcwork" JOHARNESS_CONF="$kccanon" GITHUB_ACTIONS='' \
     JOHARNESS_CHECKS=local "${kcwork}/joharness.sh" finish >/dev/null 2>&1; then
  pass "the canonical repository with no local-check is green"
else
  fail "the canonical repository with no local-check is green"
fi

# From here kcdocs declares a check that gates nothing, so the cases below
# about ci, the conf and the refusals are about those alone.
printf 'exit 0\n' >"${kcwork}/local-check"
commit_all "$kcwork" "a trivial consumer check"
git -C "$kcwork" push -q origin kcdocs 2>/dev/null
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "a consumer with a passing local-check runs it" "local-check: pass" "$out"
refute "a consumer with a local-check is not NO CHECK" "NO CHECK" "$out"
if JOHARNESS_CHECKS=local kc_rc; then
  pass "a consumer with local-check = exit 0 is green"
else
  fail "a consumer with local-check = exit 0 is green"
fi

# --- finish runs ci by absolute path ----------------------------------------
out="$(cd "$kcwork" && CLAUDE_PROJECT_DIR="$kcwork" JOHARNESS_CONF="${kcwork}/joharness.conf" \
  JOHARNESS_CHECKS=local GITHUB_ACTIONS='' bash joharness.sh finish 2>&1)"
refute "bash joharness.sh finish does not fail ci with 127" "ci: FAILED" "$out"
expect "bash joharness.sh finish reaches ci and passes" "ci: pass" "$out"

# --- a conf line never switches local mode on ------------------------------
# The conf sits outside the worktree so it cannot make the tree dirty.
kcconf="${TMP}/checks-local.conf"
printf 'JOHARNESS_CHECKS=local\n' >"$kcconf"
kc_finish_conf() {
  CLAUDE_PROJECT_DIR="$kcwork" JOHARNESS_CONF="$kcconf" \
    GITHUB_ACTIONS='' "${kcwork}/joharness.sh" finish 2>&1
}
out="$(env -u JOHARNESS_CHECKS bash -c "$(declare -f kc_finish_conf); kcwork='${kcwork}'; kcconf='${kcconf}'; kc_finish_conf")"
expect "a conf-only local line is named as ignored" \
  "joharness.conf sets JOHARNESS_CHECKS=local, which is ignored" "$out"
expect "and the finish is github mode" "checks: github." "$out"
refute "and nothing ran here" "ci: pass" "$out"
out="$(JOHARNESS_CHECKS=local kc_finish_conf)"
expect "the same conf with the environment value is local mode" \
  "finish: pass (ci and verify ran here, local-check too: JOHARNESS_CHECKS=local)" "$out"
refute "and prints no ignored line" "which is ignored" "$out"
out="$(env -u JOHARNESS_CHECKS CLAUDE_PROJECT_DIR="$kcwork" JOHARNESS_CONF="$kcconf" \
  "${kcwork}/joharness.sh" session-start </dev/null 2>/dev/null)"
expect "session start names the ignored conf line" \
  "joharness.conf JOHARNESS_CHECKS=local IGNORED" "$out"
refute "and does not announce local checks" "== Checks: LOCAL" "$out"
out="$(env -u JOHARNESS_CHECKS CLAUDE_PROJECT_DIR="$kcwork" JOHARNESS_CONF="$kcconf" \
  "${kcwork}/joharness.sh" conf 2>&1)"
expect "conf marks the ignored conf line" "(joharness.conf says local: IGNORED)" "$out"
out="$(JOHARNESS_CHECKS=bogus CLAUDE_PROJECT_DIR="$kcwork" JOHARNESS_CONF="$kcconf" \
  "${kcwork}/joharness.sh" conf 2>&1)"
refute "a bogus environment value draws no second warning from the conf check" \
  "ignoring JOHARNESS_CHECKS" "$out"
if JOHARNESS_CHECKS=local kc_rc; then
  pass "local mode is green when ci is"
else
  fail "local mode is green when ci is"
fi

# --- a failed base fetch is UNMEASURED: exit 75, never the merge signal -----
# Step 7 measures behind from a FRESH fetch; a failed one used to measure on
# the stale ref and print `finish: pass`. An origin whose URL is a path that
# does not exist fails the fetch at once; the remote-tracking refs stay, so
# every other refusal reads as before.
kc_um_rc() {
  local rc=0
  CLAUDE_PROJECT_DIR="$kcwork" JOHARNESS_CONF="${kcwork}/joharness.conf" \
    GITHUB_ACTIONS='' HANDOVER_FETCH="${HANDOVER_FETCH:-1}" JOHARNESS_CHECKS=local \
    "${kcwork}/joharness.sh" finish >/dev/null 2>&1 || rc=$?
  printf '%s' "$rc"
}
kcgit="$(git -C "$kcwork" rev-parse --absolute-git-dir)"
git -C "$kcwork" remote set-url origin "${TMP}/no-such-origin.git"
out="$(HANDOVER_FETCH=1 JOHARNESS_CHECKS=local kc_finish)"
expect "a failed base fetch is named UNMEASURED" \
  "level        UNMEASURED: the fetch of origin/main failed" "$out"
expect "a failed base fetch ends finish UNMEASURED" "finish: UNMEASURED" "$out"
refute "a failed base fetch is no finish pass" "finish: pass" "$out"
kc_um="$(HANDOVER_FETCH=1 kc_um_rc)"
if [ "$kc_um" = 75 ]; then
  pass "a failed base fetch exits 75 (UNMEASURED)"
else
  fail "a failed base fetch exits 75 (UNMEASURED)" "exit ${kc_um}"
fi
# No suite runs on a stale base: it could certify nothing, and its start
# would erase the green and certificate the run before left (verifier).
refute "an unmeasured start runs no suite" "ci: pass" "$out"
if [ -e "${kcgit}/joharness-finish-cert" ] && [ -e "${kcgit}/joharness-finish-green" ]; then
  pass "an unmeasured start keeps the last green and certificate"
else
  fail "an unmeasured start keeps the last green and certificate"
fi
rm -f "${kcgit}/joharness-finish-cert" "${kcgit}/joharness-finish-green"
HANDOVER_FETCH=1 kc_um_rc >/dev/null
if [ -e "${kcgit}/joharness-finish-cert" ] || [ -e "${kcgit}/joharness-finish-green" ]; then
  fail "an unmeasured run writes no certificate and no green"
else
  pass "an unmeasured run writes no certificate and no green"
fi
# A real red beats UNMEASURED: 1 is final, 75 would ask only for a re-run.
printf 'stray\n' >"${kcwork}/kc-stray.txt"
out="$(HANDOVER_FETCH=1 JOHARNESS_CHECKS=local kc_finish)"
kc_um="$(HANDOVER_FETCH=1 kc_um_rc)"
rm -f "${kcwork}/kc-stray.txt"
expect "a real red with a failed fetch is still finish: FAIL" "finish: FAIL" "$out"
refute "and not UNMEASURED at the verdict" "finish: UNMEASURED" "$out"
if [ "$kc_um" = 1 ]; then
  pass "a real red with a failed fetch exits 1"
else
  fail "a real red with a failed fetch exits 1" "exit ${kc_um}"
fi
# The fetch switched off is no fetch failed: today's verdict.
out="$(HANDOVER_FETCH=0 JOHARNESS_CHECKS=local kc_finish)"
kc_um="$(HANDOVER_FETCH=0 kc_um_rc)"
expect "with the fetch off a bad origin changes nothing" \
  "finish: pass (ci and verify ran here, local-check too: JOHARNESS_CHECKS=local)" "$out"
refute "with the fetch off nothing is UNMEASURED" "UNMEASURED" "$out"
if [ "$kc_um" = 0 ]; then
  pass "with the fetch off a bad origin still exits 0"
else
  fail "with the fetch off a bad origin still exits 0" "exit ${kc_um}"
fi
# A consumer with no local-check is red whatever the fetch did: no retry
# changes it, so it is no UNMEASURED (verifier round 2 r1).
git -C "$kcwork" remote set-url origin "$kcorigin"
git -C "$kcwork" checkout -qb kcnocheck main
printf 'note\n' >"${kcwork}/kc-nocheck.md"
commit_all "$kcwork" "a consumer branch with no local-check"
git -C "$kcwork" push -qu origin kcnocheck 2>/dev/null
git -C "$kcwork" remote set-url origin "${TMP}/no-such-origin.git"
out="$(HANDOVER_FETCH=1 JOHARNESS_CHECKS=local kc_finish)"
kc_um="$(HANDOVER_FETCH=1 kc_um_rc)"
expect "a failed fetch does not hide NO CHECK (unmeasured)" "NO CHECK" "$out"
expect "and the verdict is FAIL, not UNMEASURED" "finish: FAIL" "$out"
if [ "$kc_um" = 1 ]; then
  pass "a consumer with no check and an unmeasured fetch exits 1"
else
  fail "a consumer with no check and an unmeasured fetch exits 1" "exit ${kc_um}"
fi
git -C "$kcwork" remote set-url origin "$kcorigin"
# The END fetch failing (the start one fine): the green this run wrote is
# taken back. The local-check breaks the origin mid-run.
git -C "$kcwork" checkout -qb kcendfetch kcdocs
printf '#!/usr/bin/env bash\ngit -C "%s" remote set-url origin "%s"\nexit 0\n' \
  "$kcwork" "${TMP}/no-such-origin.git" >"${kcwork}/local-check"
chmod +x "${kcwork}/local-check"
commit_all "$kcwork" "a local-check that breaks the origin"
git -C "$kcwork" push -qu origin kcendfetch 2>/dev/null
out="$(HANDOVER_FETCH=1 JOHARNESS_CHECKS=local kc_finish)"
git -C "$kcwork" remote set-url origin "$kcorigin"
expect "a failed END fetch is named" "UNMEASURED at end of run" "$out"
expect "and says retry, never merge" "retry finish; never merge on this run" "$out"
expect "and ends finish UNMEASURED" "finish: UNMEASURED" "$out"
if [ -e "${kcgit}/joharness-finish-cert" ] || [ -e "${kcgit}/joharness-finish-green" ]; then
  fail "a failed END fetch leaves no certificate and no green"
else
  pass "a failed END fetch leaves no certificate and no green"
fi
git -C "$kcwork" checkout -q kcdocs

# A non-*.md file under a gated path is what makes step 7 ask for `verify`,
# and the environment layer's own answer carries through: `none` ships no
# smoke test, so this passes and the note above says such a pass proves
# nothing.
git -C "$kcwork" checkout -qb kcharness main
mkdir -p "${kcwork}/.agents/scripts"
printf '#!/usr/bin/env bash\nprintf "1 passed, 0 failed\\n"\nexit 0\n' >"${kcwork}/.agents/scripts/thing.sh"
chmod +x "${kcwork}/.agents/scripts/thing.sh"
commit_all "$kcwork" "a non-md file under a gated path"
git -C "$kcwork" push -qu origin kcharness 2>/dev/null
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "a harness diff asks for verify" \
  "verify (diff touches non-*.md harness code)" "$out"
expect "verify's verdict is read" "verify: pass" "$out"
expect "a layer with no smoke test is not sold as proof" \
  "shipping none proves nothing here" "$out"

# The *.md exclusion, which four documents state and nothing pinned: a
# markdown file UNDER a gated path must not ask for the layer's smoke test.
# The docs-only case above passes on the path, not on the suffix, so deleting
# the suffix test left every case green.
git -C "$kcwork" checkout -qb kcharnessdoc main
printf '# notes\n' >"${kcwork}/.agents/harness/notes.md"
commit_all "$kcwork" "markdown under a gated path"
git -C "$kcwork" push -qu origin kcharnessdoc 2>/dev/null
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "markdown under a gated path does not ask for verify" \
  "verify: not required" "$out"

# `git diff --name-only` C-QUOTES a non-ASCII path, and the quoted form
# matches no prefix here — so the one shape that must ask for verify was the
# one that silently skipped it. -z is what makes the answer about the file.
if [ "$HAVE_ODD_NAMES" = 1 ]; then
  git -C "$kcwork" checkout -qb kcodd main
  printf '#!/usr/bin/env bash\nprintf "1 passed, 0 failed\\n"\nexit 0\n' >"${kcwork}/.agents/harness/wéird.sh"
  chmod +x "${kcwork}/.agents/harness/wéird.sh"
  commit_all "$kcwork" "a non-ASCII path under a gated path"
  git -C "$kcwork" push -qu origin kcodd 2>/dev/null
  out="$(JOHARNESS_CHECKS=local kc_finish)"
  expect "a non-ASCII path under a gated path still asks for verify" \
    "verify (diff touches non-*.md harness code)" "$out"
else
  skip "a non-ASCII path under a gated path still asks for verify" \
    "no odd filenames on this filesystem"
fi

# `ci` red is the feature's headline claim, and asserting on a string `cmd_ci`
# prints itself pinned nothing: with the verdict never read, every other case
# here stayed green. A bash syntax error reds `ci` whatever the toolchain.
git -C "$kcwork" checkout -qb kcbroken main
mkdir -p "${kcwork}/.agents/scripts"
printf '#!/usr/bin/env bash\nif [ 1 = 1 ; then\n' >"${kcwork}/.agents/scripts/broken.sh"
# A passing check, so the red below is ci's and not a missing local-check's.
# It leaves a mark, so the case below can tell whether it ran.
printf '#!/usr/bin/env bash\n: >"%s"\nexit 0\n' "${TMP}/kc-local-ran" >"${kcwork}/local-check"
chmod +x "${kcwork}/local-check"
commit_all "$kcwork" "a script that does not parse"
git -C "$kcwork" push -qu origin kcbroken 2>/dev/null
rm -f "${TMP}/kc-local-ran"
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "a red ci is a red finish" "ci: FAILED — not mergeable" "$out"
if JOHARNESS_CHECKS=local kc_rc; then
  fail "a red ci is a red merge"
else
  pass "a red ci is a red merge"
fi
# A red ci already decides the merge, and a red run certifies nothing: the
# suites spent 71 min on such a head in gx (2026-12-02).
expect "a red ci says local-check was not run" "NOT run — ci or verify did not pass above" "$out"
if [ -e "${TMP}/kc-local-ran" ]; then
  fail "a red ci runs no local-check"
else
  pass "a red ci runs no local-check"
fi

# `ci` returns 0 with shellcheck SKIPPED when the tool is absent and
# uninstallable off a runner. That is the right call there and the wrong one
# here: this mode stands in for a workflow that reds for exactly that, so a
# pass on it merges code the mode it replaces would have stopped.
#
# A PATH of symlinks to everything the real one carries EXCEPT shellcheck —
# dropping the directories that hold one takes /usr/bin with it, and with it
# git, awk and sed. Fake apt-get and brew go in front so `ensure_shellcheck`
# fails in two forks rather than reaching a package manager from a test. The
# farm is then checked both ways: shellcheck gone, and the tools `ci` needs
# still there. A case that cannot build the environment it is about skips
# rather than asserting something else. ~2s, once.
# Every occurrence of a name is kept, in PATH order, one farm layer per
# occurrence: a wrapper that execs the next copy on PATH (a hosted session's
# `rm` guard) finds it in the next layer, where one layer gave it none and
# `finish` died on `rm: command not found`.
git -C "$kcwork" checkout -q kcdocs
mkdir -p "${TMP}/nosc"
printf '#!/bin/sh\nexit 1\n' >"${TMP}/nosc/apt-get"
printf '#!/bin/sh\nexit 1\n' >"${TMP}/nosc/brew"
chmod +x "${TMP}/nosc/apt-get" "${TMP}/nosc/brew"
kc_layers=0
while IFS= read -r kc_dir; do
  [ -d "$kc_dir" ] || continue
  for kc_exe in "$kc_dir"/*; do
    kc_base="${kc_exe##*/}"
    [ "$kc_base" = shellcheck ] && continue
    kc_l=1
    while [ -e "${TMP}/scfree${kc_l}/${kc_base}" ] ||
          [ -L "${TMP}/scfree${kc_l}/${kc_base}" ]; do
      kc_l=$((kc_l + 1))
    done
    if [ "$kc_l" -gt "$kc_layers" ]; then
      mkdir -p "${TMP}/scfree${kc_l}"
      kc_layers="$kc_l"
    fi
    ln -s "$kc_exe" "${TMP}/scfree${kc_l}/${kc_base}" 2>/dev/null
  done
done < <(printf '%s\n' "$PATH" | tr ':' '\n')
kc_nopath="${TMP}/nosc"
kc_l=1
while [ "$kc_l" -le "$kc_layers" ]; do
  kc_nopath="${kc_nopath}:${TMP}/scfree${kc_l}"
  kc_l=$((kc_l + 1))
done
kc_usable=1
PATH="$kc_nopath" command -v shellcheck >/dev/null 2>&1 && kc_usable=0
for kc_tool in git bash awk sed grep find sort mktemp tr; do
  PATH="$kc_nopath" command -v "$kc_tool" >/dev/null 2>&1 || kc_usable=0
done
if [ "$kc_usable" = 1 ]; then
  out="$(PATH="$kc_nopath" JOHARNESS_CHECKS=local kc_finish)"
  if PATH="$kc_nopath" JOHARNESS_CHECKS=local kc_rc; then
    kc_sc_red=0
  else
    kc_sc_red=1
  fi
  expect "a skipped shellcheck is not the bar this mode stands in for" \
    "ci: pass with shellcheck SKIPPED" "$out"
  if [ "$kc_sc_red" = 1 ]; then
    pass "a skipped shellcheck is a red merge"
  else
    fail "a skipped shellcheck is a red merge"
  fi
else
  skip "a skipped shellcheck is not the bar this mode stands in for" \
    "no PATH without shellcheck that still carries what ci needs"
  skip "a skipped shellcheck is a red merge" \
    "no PATH without shellcheck that still carries what ci needs"
fi

# A branch cut the documented way — from a fresh-fetched base — carries an
# upstream naming the BASE branch, and `git push origin <branch>` leaves it
# there. Reading that upstream as this branch's tip refused a pushed branch
# as unpushed, with a remedy that never cleared it.
git -C "$kcwork" checkout -q -b kcupstream origin/main
printf 'work\n' >"${kcwork}/kcupstream.txt"
commit_all "$kcwork" "cut from origin/main, pushed without -u"
git -C "$kcwork" push -q origin kcupstream 2>/dev/null
out="$(JOHARNESS_CHECKS=local kc_finish)"
refute "an upstream naming the base branch is not this branch's tip" \
  "UNPUSHED" "$out"
expect "the pushed branch is certified" "pushed, clean," "$out"

# --- local: the refusals ---------------------------------------------------
# Each one is about the same question — is the tree these commands see the
# tree that merges — and each one comes BEFORE the run, so a refusal costs
# no suite.
git -C "$kcwork" checkout -q kcdocs
printf 'edited\n' >>"${kcwork}/docs/note.md"
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "an uncommitted change is refused" "UNCOMMITTED  docs/note.md" "$out"
expect "a refusal spends no suite run" \
  "ci and verify NOT run" "$out"
refute "a refusal does not report a ci verdict" "ci: pass" "$out"
if JOHARNESS_CHECKS=local kc_rc; then
  fail "an uncommitted change is red"
else
  pass "an uncommitted change is red"
fi
git -C "$kcwork" checkout -q -- docs/note.md

# The arm that can produce a FALSE green rather than a false red: a file only
# this machine has can satisfy a check that fails on a runner. Named with a
# space, because porcelain quotes such a path and the last-field read that
# every other reader in this file had to be fixed for would print half of it.
if [ "$HAVE_ODD_NAMES" = 1 ]; then
  printf 'scratch\n' >"${kcwork}/stray note.txt"
  out="$(JOHARNESS_CHECKS=local kc_finish)"
  expect "an untracked path is refused, whole" \
    "UNCOMMITTED  stray note.txt" "$out"
  rm -f "${kcwork}/stray note.txt"
else
  skip "an untracked path is refused, whole" "no odd filenames on this filesystem"
fi

# The path is file text (issue #1050). Byte escapes: `\u202e` writes literal
# text in a POSIX locale.
if [ "$HAVE_ODD_NAMES" = 1 ]; then
  _kcbidi=$'u\342\200\256.md'
  printf 'scratch\n' >"${kcwork}/${_kcbidi}"
  out="$(JOHARNESS_CHECKS=local kc_finish)"
  expect "an untracked bidi path prints as ?" "UNCOMMITTED  u?.md" "$out"
  refute "no bidi override in the refusal" $'\342\200\256' "$out"
  rm -f "${kcwork}/${_kcbidi}"
else
  skip "an untracked bidi path prints as ?" "no odd filenames on this filesystem"
fi

# A head nobody pushed is not a merge candidate.
printf 'unpushed\n' >>"${kcwork}/docs/note.md"
commit_all "$kcwork" "a commit that stays here"
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "an unpushed head is refused" "HEAD is not origin/kcdocs" "$out"
git -C "$kcwork" push -q origin kcdocs 2>/dev/null

# No remote tip at all is the same refusal with the other remedy.
git -C "$kcwork" checkout -qb kclonely main
printf 'lonely\n' >"${kcwork}/lonely.txt"
commit_all "$kcwork" "never pushed anywhere"
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "a branch with no remote tip is refused" \
  "no remote tip for this branch: git push -u origin kclonely" "$out"

# Behind the base branch is step 7's condition in both modes and a red in this
# one only: nothing in this mode ever runs against a merge of head and base,
# so a stale tip is a gate testing the wrong tree. Under github a pull request
# run tests that merge, and this command has nothing to add to a written rule.
git -C "$kcwork" checkout -q main
printf 'base moved\n' >"${kcwork}/base.txt"
commit_all "$kcwork" "the base branch moves"
git -C "$kcwork" push -q origin main 2>/dev/null
git -C "$kcwork" checkout -q kcdocs
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "a branch behind the base branch is refused" \
  "1 commit(s) behind origin/main" "$out"
expect "the behind refusal names the fetch it counted without" \
  "git fetch origin main" "$out"
out="$(kc_finish)"
refute "github mode leaves behind to step 7's own rule" \
  "commit(s) behind origin/main" "$out"

git -C "$kcwork" merge -q --no-edit origin/main
git -C "$kcwork" push -q origin kcdocs 2>/dev/null

# Detached HEAD answers the pushed question with `origin/HEAD`, which in most
# clones is a symbolic ref to the base branch — so a detached checkout sitting
# there would read as pushed, clean and 0 behind and certify a merge that does
# not exist.
git -C "$kcwork" checkout -q --detach
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "a detached HEAD is refused" "DETACHED     no branch here" "$out"
refute "a detached HEAD runs nothing" "ci: pass" "$out"
git -C "$kcwork" checkout -q kcdocs

# A shallow clone cannot see the two tips' common history, so counting
# HEAD..<base> there returns the base branch's whole visible depth and every
# branch reads as behind. Not measurable is not behind, and it is not a red.
kcshallow="${TMP}/checksshallow"
# The checkout comes first and the guard reads its result: a bare origin whose
# HEAD names a branch it does not have clones with no worktree at all, and a
# guard placed before the checkout would skip these cases for that alone.
if git clone -q --depth 1 --no-single-branch "file://${kcorigin}" "$kcshallow" \
     2>/dev/null && git -C "$kcshallow" checkout -q kcdocs 2>/dev/null &&
   [ -e "${kcshallow}/joharness.sh" ]; then
  out="$(CLAUDE_PROJECT_DIR="$kcshallow" JOHARNESS_CONF="${kcshallow}/joharness.conf" \
    GITHUB_ACTIONS='' JOHARNESS_CHECKS=local "${kcshallow}/joharness.sh" finish 2>&1)"
  expect "a shallow checkout cannot count behind, and does not red for it" \
    "not measurable here (no merge-base: shallow checkout)" "$out"
  expect "a shallow checkout is told its ci is the weaker one" \
    "This clone is SHALLOW" "$out"
  refute "not measurable is not behind" "commit(s) behind" "$out"
  expect "the head line claims no count it could not take" \
    "pushed, clean, behind not measurable" "$out"
else
  skip "a shallow checkout cannot count behind, and does not red for it" \
    "no shallow clone from this fixture"
  skip "a shallow checkout is told its ci is the weaker one" \
    "no shallow clone from this fixture"
  skip "not measurable is not behind" "no shallow clone from this fixture"
  skip "the head line claims no count it could not take" \
    "no shallow clone from this fixture"
fi

# --- local: red above means the suites do not run at all -------------------
# The checks answer about the head that merges, and a head still carrying its
# own workstream file is not that head yet.
printf -- '---\nworkstream: kc\nstatus: in-progress\n---\n' \
  >"${kcwork}/docs/handover/kc.md"
commit_all "$kcwork" "claim, not yet retired"
git -C "$kcwork" push -q origin kcdocs 2>/dev/null
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "a red finish does not spend a suite run" \
  "NOT run. This merge is red" "$out"
refute "a red finish reports no ci verdict" "ci: pass" "$out"
out="$(kc_finish)"
expect "github mode still says who the gate is when finish is red" \
  "checks: github." "$out"

# --- session start announces the armed mode --------------------------------
kc_session() {
  CLAUDE_PROJECT_DIR="$kcwork" JOHARNESS_CONF="${kcwork}/joharness.conf" \
    "${kcwork}/joharness.sh" session-start </dev/null 2>/dev/null
}
out="$(JOHARNESS_CHECKS=local kc_session)"
expect "session start announces local checks" "== Checks: LOCAL" "$out"
expect "session start says what finish will do" \
  "does NOT wait for GitHub Actions" "$out"
out="$(kc_session)"
refute "session start is silent under the default" "== Checks: LOCAL" "$out"

# --- local: the consumer's one declared check ------------------------------
# gx merged under `finish: pass` with its own audit red, because nothing but
# prose ran it. A `local-check` at the root is the one command a consumer puts
# behind the verdict; each case below reds without the code that reads it.
# Branches start from main before main carries a check, then main gets one.
git -C "$kcwork" checkout -qb kclcnone main
git -C "$kcwork" push -qu origin kclcnone 2>/dev/null
# An ignored copy is not the head's: running it would gate on a file no
# merge carries.
printf 'local-check\n' >>"${kcwork}/.git/info/exclude"
printf 'echo ignored copy\nexit 1\n' >"${kcwork}/local-check"
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "an ignored local-check is named and not run" \
  "local-check: here but not in HEAD (ignored?)" "$out"
refute "an ignored local-check gates nothing" "ignored copy" "$out"
# Not in HEAD is not declared: the red is the missing check's, never the
# ignored copy's exit 1.
expect "an ignored local-check is no declared check" \
  "NO CHECK     no consumer check declared (local-check)" "$out"
refute "an ignored local-check's own exit is not the red" \
  "local-check: FAILED" "$out"
if JOHARNESS_CHECKS=local kc_rc; then
  fail "an ignored local-check leaves the consumer red"
else
  pass "an ignored local-check leaves the consumer red"
fi
rm -f "${kcwork}/local-check"
sed -i.bak '/^local-check$/d' "${kcwork}/.git/info/exclude"
rm -f "${kcwork}/.git/info/exclude.bak"

# Mode 644 on purpose: the gate runs it with bash, so the bit never matters.
git -C "$kcwork" checkout -qb kclc main
printf 'echo checking\necho all good\n\n' >"${kcwork}/local-check"
chmod 644 "${kcwork}/local-check"
commit_all "$kcwork" "declare the consumer check"
git -C "$kcwork" push -qu origin kclc 2>/dev/null
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "a passing check is a pass" "local-check: pass" "$out"
expect "its last non-empty line is shown" "last line: all good" "$out"
expect "its elapsed time is shown" "elapsed " "$out"
if [ ! -x "${kcwork}/local-check" ]; then
  expect "a non-executable check still runs" "local-check: pass" "$out"
else
  skip "a non-executable check still runs" "chmod 644 left the bit set here"
fi
expect "the pass line names the check it ran" \
  "finish: pass (ci and verify ran here, local-check too" "$out"
expect "a branch adding the check says so" "CHECK CHANGED on this branch" "$out"
refute "a declared check is not reported missing" \
  "no consumer check declared" "$out"
if JOHARNESS_CHECKS=local kc_rc; then
  pass "a passing check is a green finish"
else
  fail "a passing check is a green finish"
fi

printf 'echo checking\necho audit broken\nexit 1\n' >"${kcwork}/local-check"
commit_all "$kcwork" "the check goes red"
git -C "$kcwork" push -q origin kclc 2>/dev/null
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "a failing check is named failed" "local-check: FAILED (exit 1)" "$out"
expect "a failing check names its last line" "last line: audit broken" "$out"
refute "a red check never reads as the pass line" \
  "finish: pass" "$out"
if JOHARNESS_CHECKS=local kc_rc; then
  fail "a failing check is a red finish"
else
  pass "a failing check is a red finish"
fi

# The base branch carries the check; a branch that leaves it alone runs it
# without the CHECK CHANGED line.
git -C "$kcwork" checkout -q main
printf 'echo base check ok\n' >"${kcwork}/local-check"
commit_all "$kcwork" "the base branch declares a check"
git -C "$kcwork" push -q origin main 2>/dev/null
git -C "$kcwork" checkout -qb kclcsame main
printf 'same\n' >"${kcwork}/kclcsame.txt"
commit_all "$kcwork" "work that leaves the check alone"
git -C "$kcwork" push -qu origin kclcsame 2>/dev/null
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "an unchanged check runs" "last line: base check ok" "$out"
refute "an unchanged check is not CHECK CHANGED" "CHECK CHANGED" "$out"

# Deleting it is the strongest weakening, and reads as "none declared" unless
# the diff against the base is taken before the absence.
git -C "$kcwork" checkout -qb kclcgone main
git -C "$kcwork" rm -q local-check
git -C "$kcwork" commit -qm "the check goes away"
git -C "$kcwork" push -qu origin kclcgone 2>/dev/null
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "a branch deleting the check says CHECK CHANGED" \
  "CHECK CHANGED on this branch" "$out"
expect "and then that none is declared" \
  "no consumer check declared (local-check)" "$out"
if JOHARNESS_CHECKS=local kc_rc; then
  fail "a branch deleting the check is a red merge"
else
  pass "a branch deleting the check is a red merge"
fi

# Over the bound is red and says timeout, never a skip. 0 minutes = one
# second; the check's own child must die with it, or it outlives finish —
# one that ignores TERM too, which only the group KILL reaches.
kc_child="${TMP}/kclc-child.pid"
git -C "$kcwork" checkout -qb kclcslow main
printf 'echo started\nbash -c '"'"'trap "" TERM; sleep 30'"'"' &\necho $! >%q\nsleep 30\necho finished\n' \
  "$kc_child" >"${kcwork}/local-check"
commit_all "$kcwork" "a check that outlives its bound"
git -C "$kcwork" push -qu origin kclcslow 2>/dev/null
kc_t0=$SECONDS
out="$(JOHARNESS_LOCAL_CHECK_MINUTES=0 JOHARNESS_CHECKS=local kc_finish)"
kc_el=$((SECONDS - kc_t0))
expect "a check over its bound is a timeout" "FAILED — timeout after 1s" "$out"
refute "a timed-out check never finished" "last line: finished" "$out"
if [ "$kc_el" -lt 25 ]; then
  pass "the bound stops the check, not the check's end"
else
  fail "the bound stops the check, not the check's end (${kc_el}s)"
fi
# Dead, not reaped: an orphan's zombie waits on a PID 1 that may never reap
# it, and kill -0 answers yes for a zombie.
# A ps that cannot answer for this shell would read every child as dead.
kc_ps=0
case "$(ps -o stat= -p "$$" 2>/dev/null)" in [A-Z]*) kc_ps=1 ;; esac
kc_alive() {
  case "$(ps -o stat= -p "$1" 2>/dev/null)" in '' | Z*) return 1 ;; esac
}
if [ "$kc_ps" != 1 ]; then
  skip "a child ignoring TERM dies with the bound" "no ps -o stat= here"
elif [ -s "$kc_child" ] && ! kc_alive "$(cat "$kc_child")"; then
  pass "a child ignoring TERM dies with the bound"
else
  fail "a child ignoring TERM dies with the bound"
fi
[ ! -s "$kc_child" ] || kill -KILL "$(cat "$kc_child")" 2>/dev/null || :
rm -f "$kc_child"

# Ctrl-C on finish reaches the terminal's group only; the check sits in its
# own, so without the trap it runs on for the whole bound. finish goes in a
# group of its own here and the group gets the INT, as a terminal sends it.
git -C "$kcwork" checkout -qb kclcint main
printf 'sleep 30 &\necho $! >%q\nwait\n' "$kc_child" >"${kcwork}/local-check"
commit_all "$kcwork" "a check that would outlive an abort"
git -C "$kcwork" push -qu origin kclcint 2>/dev/null
if [ "$kc_ps" = 1 ]; then
  set -m
  JOHARNESS_CHECKS=local kc_finish >/dev/null 2>&1 &
  kc_fpid=$!
  set +m
  for _ in $(seq 1 600); do [ -s "$kc_child" ] && break; sleep 0.1; done
  sleep 0.5
  kill -INT -- "-${kc_fpid}" 2>/dev/null
  wait "$kc_fpid" 2>/dev/null || :
  sleep 1
  if [ -s "$kc_child" ] && ! kc_alive "$(cat "$kc_child")"; then
    pass "Ctrl-C on finish takes the check down with it"
  else
    fail "Ctrl-C on finish takes the check down with it"
  fi
  [ ! -s "$kc_child" ] || kill -KILL "$(cat "$kc_child")" 2>/dev/null || :
else
  skip "Ctrl-C on finish takes the check down with it" "no ps -o stat= here"
fi
rm -f "$kc_child"
if JOHARNESS_LOCAL_CHECK_MINUTES=0 JOHARNESS_CHECKS=local kc_rc; then
  fail "a timed-out check is a red finish"
else
  pass "a timed-out check is a red finish"
fi

# A signal to finish's pid alone — `timeout --foreground`, a tool killing one
# pid, KILL — never reaches run_check's subshell, and in chrsctl/gx a
# killed finish's suite ran on beside the next one's (2026-12-02). The
# check's watcher polls finish's pid. Same run: the log path is said on
# stderr while the check runs, and that file is where its output grows.
git -C "$kcwork" checkout -qb kclcpid main
printf 'echo started\nsleep 30 &\necho $! >%q\nwait\n' "$kc_child" >"${kcwork}/local-check"
commit_all "$kcwork" "a check that would outlive its finish"
git -C "$kcwork" push -qu origin kclcpid 2>/dev/null
kc_err="${TMP}/kclcpid.err"
# The timed-out run above leaves its pid file: a stale one ends the wait
# below before this finish has started.
rm -f "$kc_child"
CLAUDE_PROJECT_DIR="$kcwork" JOHARNESS_CONF="${kcwork}/joharness.conf" \
  GITHUB_ACTIONS='' JOHARNESS_CHECKS=local "${kcwork}/joharness.sh" finish \
  >/dev/null 2>"$kc_err" &
kc_fpid=$!
for _ in $(seq 1 600); do [ -s "$kc_child" ] && break; sleep 0.1; done
kc_log="$(sed -n 's/^finish: local-check running .* progress: tail -f //p' "$kc_err")"
if [ -n "$kc_log" ] && [ -s "$kc_child" ]; then
  pass "finish names the check's log as the check starts"
else
  fail "finish names the check's log as the check starts"
fi
for _ in $(seq 1 50); do grep -q started "$kc_log" 2>/dev/null && break; sleep 0.1; done
if [ -n "$kc_log" ] && grep -q started "$kc_log" 2>/dev/null; then
  pass "the named log holds the running check's output"
else
  fail "the named log holds the running check's output"
fi
kc_namedpid="$(sed -n 's/^finish: local-check running (pid \([0-9]*\),.*/\1/p' "$kc_err")"
if [ -n "$kc_namedpid" ] && [ "$kc_namedpid" = "$kc_fpid" ] && kill -0 "$kc_fpid" 2>/dev/null; then
  kc_pidlive=1
else
  kc_pidlive=0
fi
kill -TERM "$kc_fpid" 2>/dev/null
wait "$kc_fpid" 2>/dev/null || :
if [ "$kc_pidlive" = 1 ] && ! kill -0 "$kc_namedpid" 2>/dev/null; then
  pass "finish names its pid on the check-start line (live while it runs, dead after)"
else
  fail "finish names its pid on the check-start line (live while it runs, dead after)"
fi
if [ "$kc_ps" != 1 ]; then
  skip "TERM to finish's pid alone takes the check down" "no ps -o stat= here"
else
  for _ in $(seq 1 100); do
    if [ -s "$kc_child" ] && kc_alive "$(cat "$kc_child")"; then sleep 0.1; else break; fi
  done
  if [ -s "$kc_child" ] && ! kc_alive "$(cat "$kc_child")"; then
    pass "TERM to finish's pid alone takes the check down"
  else
    fail "TERM to finish's pid alone takes the check down"
  fi
fi
[ ! -s "$kc_child" ] || kill -KILL "$(cat "$kc_child")" 2>/dev/null || :
rm -f "$kc_child" "$kc_err"

# A child that makes its own process group — timeout(1) does, as gx's
# `timeout -k 30 2760 scripts/crm-all.sh` did — is outside the check's group:
# the bound's group kill misses it. set -m makes one the same way.
git -C "$kcwork" checkout -qb kclcgrp main
printf 'set -m\nsleep 30 &\necho $! >%q\nwait\n' "$kc_child" >"${kcwork}/local-check"
commit_all "$kcwork" "a check whose child leaves its group"
git -C "$kcwork" push -qu origin kclcgrp 2>/dev/null
rm -f "$kc_child"
JOHARNESS_LOCAL_CHECK_MINUTES=0 JOHARNESS_CHECKS=local kc_rc || :
if [ "$kc_ps" != 1 ]; then
  skip "the bound takes down a child in a group of its own" "no ps -o stat= here"
elif [ -s "$kc_child" ] && ! kc_alive "$(cat "$kc_child")"; then
  pass "the bound takes down a child in a group of its own"
else
  fail "the bound takes down a child in a group of its own"
fi
[ ! -s "$kc_child" ] || kill -KILL "$(cat "$kc_child")" 2>/dev/null || :
rm -f "$kc_child"

# --- CATCH-UP: a certified head that only merged the base in ---------------
# chrsctl/gx #1417: a 27-minute local-check on a base moving 3-20 commits a
# run never reached 0 behind. A full green certifies (head, base) in the git
# dir; a head that is exactly that head merged clean with the base, sharing
# no changed path, re-runs ci and carries local-check. Every other shape is
# the full run, naming why. The counter proves which ran.
kccu_ran="${TMP}/kccu-ran"
: >"$kccu_ran"
kccu_count() { wc -l <"$kccu_ran" | tr -d ' '; }
kccu_main() { # <file> <line>: one commit on origin/main, pushed
  git -C "$kcwork" checkout -q main
  git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
  printf '%s\n' "$2" >>"${kcwork}/$1"
  commit_all "$kcwork" "main: $1"
  git -C "$kcwork" push -q origin main 2>/dev/null
  git -C "$kcwork" checkout -q kccu
}
kccu_sync() { # merge origin/main into kccu, push
  git -C "$kcwork" fetch -q origin main 2>/dev/null
  git -C "$kcwork" merge -q --no-edit origin/main >/dev/null 2>&1
  git -C "$kcwork" push -q origin HEAD 2>/dev/null
}
git -C "$kcwork" checkout -q main
seq 1 10 >"${kcwork}/docs-shared.txt"
commit_all "$kcwork" "main: a file both sides may touch"
git -C "$kcwork" push -q origin main 2>/dev/null
git -C "$kcwork" checkout -qb kccu main
printf 'echo ran >>%q\nexit 0\n' "$kccu_ran" >"${kcwork}/local-check"
sed -i '1s/.*/one/' "${kcwork}/docs-shared.txt"
commit_all "$kcwork" "kccu: own work and a counting check"
git -C "$kcwork" push -qu origin kccu 2>/dev/null
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "catch-up: the first green is the full run" \
  "finish: pass (ci and verify ran here, local-check too" "$out"
expect "catch-up: and its local-check ran once" "1" "$(kccu_count)"

# Over the bound is the full run, which certifies the merged head.
# The base move is a merged pull request: a side commit plus a --no-ff merge,
# so 2 commits and 1 first-parent merge (a hard-coded count cannot pass).
git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
git -C "$kcwork" checkout -qb kccu-pr main
printf 'a\n' >>"${kcwork}/docs-a.txt"
commit_all "$kcwork" "pr: docs-a.txt"
git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --no-ff -m "main: merge pr" kccu-pr >/dev/null 2>&1
git -C "$kcwork" push -q origin main 2>/dev/null
git -C "$kcwork" checkout -q kccu
kccu_sync
# The bound counts first-parent commits: a 2-commit pull request is ONE, so
# a bound of 1 still catches up (chrsctl/gx #1696: commits counted, every
# catch-up after a full run was refused).
out="$(JOHARNESS_CATCHUP_COMMITS=1 JOHARNESS_CHECKS=local kc_finish)"
expect "catch-up: a 2-commit pull request is one first-parent commit, inside a bound of 1" \
  "CATCH-UP     HEAD = certified" "$out"
refute "catch-up: and never refused as over the bound" "over JOHARNESS_CATCHUP_COMMITS" "$out"
expect "catch-up: inside the bound runs no local-check" "1" "$(kccu_count)"
out="$(JOHARNESS_CATCHUP_COMMITS=0 JOHARNESS_CHECKS=local kc_finish)"
expect "catch-up: over JOHARNESS_CATCHUP_COMMITS is the full run, named" \
  "2 commit(s) (1 first-parent merge(s)) of origin/main since: 1 first-parent commit(s), over JOHARNESS_CATCHUP_COMMITS=0" "$out"
expect "catch-up: over the bound runs local-check" "2" "$(kccu_count)"

# The case this exists for: disjoint base commits, clean merge.
kccu_main docs-b.txt b
kccu_sync
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "catch-up: a clean disjoint merge re-certifies on ci" \
  "CATCH-UP     HEAD = certified" "$out"
expect "catch-up: the CATCH-UP line prints the merge count" \
  "commit(s) (0 first-parent merge(s)) of origin/main" "$out"
expect "catch-up: ci still runs" "ci: pass" "$out"
expect "catch-up: local-check is named carried, not run" \
  "local-check: carried by CATCH-UP above, NOT run on this head" "$out"
expect "catch-up: the verdict says carried, never ran" \
  "finish: pass (ci and verify ran here, local-check carried by CATCH-UP" "$out"
expect "catch-up: local-check did not run" "2" "$(kccu_count)"
if JOHARNESS_CHECKS=local kc_rc; then
  pass "catch-up: the catch-up head is a green finish"
else
  fail "catch-up: the catch-up head is a green finish"
fi
expect "catch-up: nor did the rc run" "2" "$(kccu_count)"

# A path both sides changed: the merge is clean, the result is not proven,
# so local-check re-runs on it (RETEST, "The finish loop").
kccu_main docs-shared.txt eleven
kccu_sync
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "catch-up: a shared path is a RETEST, named" \
  "path(s) to retest, first docs-shared.txt" "$out"
expect "catch-up: a shared path runs local-check" "3" "$(kccu_count)"

# More on the head than the clean merge: a commit of its own after it.
kccu_main docs-c.txt c
kccu_sync
printf 'more\n' >"${kcwork}/docs-own.txt"
commit_all "$kcwork" "kccu: more own work"
git -C "$kcwork" push -q origin kccu 2>/dev/null
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "catch-up: own work after the merge is the full run, named" \
  "HEAD changed docs-own.txt, which neither side nor the merge did" "$out"
expect "catch-up: own work runs local-check" "4" "$(kccu_count)"

# The base changed the check itself (an identical add merges clean).
git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
git -C "$kcwork" show kccu:local-check >"${kcwork}/local-check"
commit_all "$kcwork" "main: local-check"
git -C "$kcwork" push -q origin main 2>/dev/null
git -C "$kcwork" checkout -q kccu
kccu_sync
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "catch-up: the base changing local-check is the full run, named" \
  "origin/main changed local-check itself since" "$out"
expect "catch-up: and local-check runs" "5" "$(kccu_count)"
git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
git -C "$kcwork" rm -q local-check docs-shared.txt docs-a.txt docs-b.txt docs-c.txt
commit_all "$kcwork" "main: drop the catch-up fixture"
git -C "$kcwork" push -q origin main 2>/dev/null

# The base moves DURING the full run (origin/main is shared by every
# worktree): the certificate names the tip the suites tested, never the one
# after them, or a catch-up carries local-check over a commit that changed
# the branch's own file and that no check ever saw.
kccr_clone="${TMP}/kccr-clone"
seq 1 10 >"${kcwork}/kccr.txt"
commit_all "$kcwork" "main: a file the race edits"
git -C "$kcwork" push -q origin main 2>/dev/null
git clone -q -b main "$kcorigin" "$kccr_clone" 2>/dev/null
git -C "$kccr_clone" config user.email t@example.invalid
git -C "$kccr_clone" config user.name t
git -C "$kcwork" checkout -qb kccr main
printf 'if [ ! -e %q ]; then : >%q; sed -i "10s/.*/TEN/" %q/kccr.txt; git -C %q commit -qam race; git -C %q push -q origin HEAD:main; git -C %q fetch -q origin main; fi\necho ran >>%q\nexit 0\n' \
  "${TMP}/kccr-once" "${TMP}/kccr-once" "$kccr_clone" "$kccr_clone" "$kccr_clone" "$kcwork" "$kccu_ran" \
  >"${kcwork}/local-check"
sed -i '1s/.*/one/' "${kcwork}/kccr.txt"
commit_all "$kcwork" "kccr: own edit and a check that races the base"
git -C "$kcwork" push -qu origin kccr 2>/dev/null
: >"$kccu_ran"
JOHARNESS_CHECKS=local HANDOVER_FETCH=0 kc_finish >/dev/null || :
git -C "$kccr_clone" pull -q --no-rebase origin main 2>/dev/null
printf 'd\n' >"${kccr_clone}/docs-d.txt"
git -C "$kccr_clone" add docs-d.txt
git -C "$kccr_clone" commit -qm "main: disjoint"
git -C "$kccr_clone" push -q origin HEAD:main 2>/dev/null
kccu_sync
out="$(JOHARNESS_CHECKS=local kc_finish)"
refute "catch-up: a base that moved mid-run is not certified as tested" \
  "CATCH-UP     HEAD = certified" "$out"
expect "catch-up: the race commit's shared file forces a retest of it" \
  "path(s) to retest, first kccr.txt" "$out"
expect "catch-up: and local-check runs on the merged head" "2" "$(kccu_count)"
git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
git -C "$kcwork" rm -q kccr.txt docs-d.txt
commit_all "$kcwork" "main: drop the race fixture"
git -C "$kcwork" push -q origin main 2>/dev/null
rm -rf "$kccr_clone" "${TMP}/kccr-once"

# The first retest path is file text (issue #1050).
if [ "$HAVE_ODD_NAMES" = 1 ]; then
  _kcrt=$'rt\342\200\256.txt'
  git -C "$kcwork" checkout -q main
  seq 1 10 >"${kcwork}/${_kcrt}"
  commit_all "$kcwork" "main: a bidi file both sides touch"
  git -C "$kcwork" push -q origin main 2>/dev/null
  git -C "$kcwork" checkout -qb kcrt main
  printf 'exit 0\n' >"${kcwork}/local-check"
  sed -i '1s/.*/one/' "${kcwork}/${_kcrt}"
  commit_all "$kcwork" "kcrt: own edit"
  git -C "$kcwork" push -qu origin kcrt 2>/dev/null
  JOHARNESS_CHECKS=local kc_finish >/dev/null || :
  git -C "$kcwork" checkout -q main
  sed -i '10s/.*/TEN/' "${kcwork}/${_kcrt}"
  commit_all "$kcwork" "main: edits it too"
  git -C "$kcwork" push -q origin main 2>/dev/null
  git -C "$kcwork" checkout -q kcrt
  git -C "$kcwork" merge -q --no-edit main >/dev/null 2>&1
  git -C "$kcwork" push -q origin HEAD 2>/dev/null
  out="$(JOHARNESS_CHECKS=local kc_finish)"
  expect "retest: the first path prints, controls as ?" \
    "path(s) to retest, first rt?.txt" "$out"
  refute "retest: no bidi override" $'\342\200\256' "$out"
  # A path neither side changed, added by the merge commit itself, is named in
  # the refusal's reason.
  JOHARNESS_CHECKS=local kc_finish >/dev/null || :
  git -C "$kcwork" checkout -q main
  printf 'x\n' >"${kcwork}/rt-base.txt"
  commit_all "$kcwork" "main: disjoint"
  git -C "$kcwork" push -q origin main 2>/dev/null
  git -C "$kcwork" checkout -q kcrt
  git -C "$kcwork" merge -q --no-commit --no-ff main >/dev/null 2>&1
  _kcst=$'st\342\200\256.txt'
  printf 'stray\n' >"${kcwork}/${_kcst}"
  commit_all "$kcwork" "a merge that adds a file"
  git -C "$kcwork" push -q origin HEAD 2>/dev/null
  out="$(JOHARNESS_CHECKS=local kc_finish)"
  expect "no catch-up: the reason's path prints, controls as ?" \
    "HEAD changed st?.txt, which neither side" "$out"
  refute "no catch-up: no bidi override" $'\342\200\256' "$out"
  git -C "$kcwork" checkout -q main
  git -C "$kcwork" rm -q "$_kcrt" rt-base.txt
  commit_all "$kcwork" "main: drop the bidi fixture"
  git -C "$kcwork" push -q origin main 2>/dev/null
  rm -f "$(git -C "$kcwork" rev-parse --absolute-git-dir)/joharness-finish-cert"
else
  skip "retest: the first path prints, controls as ?" "no odd filenames on this filesystem"
fi

# A commit landing on the branch mid-run is a head no suite saw: no
# certificate names it.
git -C "$kcwork" checkout -qb kcmid main
printf 'if [ ! -e %q ]; then : >%q; printf x >kcmid.txt; git add kcmid.txt; git commit -qm mid; fi\nexit 0\n' \
  "${TMP}/kcmid-once" "${TMP}/kcmid-once" >"${kcwork}/local-check"
commit_all "$kcwork" "kcmid: a check that commits on the branch"
git -C "$kcwork" push -qu origin kcmid 2>/dev/null
JOHARNESS_CHECKS=local kc_finish >/dev/null
kcmid_cert="$(git -C "$kcwork" rev-parse --absolute-git-dir)/joharness-finish-cert"
if [ -e "$kcmid_cert" ] &&
   grep -qx "head=$(git -C "$kcwork" rev-parse HEAD)" "$kcmid_cert"; then
  fail "catch-up: a head committed mid-run is never certified"
else
  pass "catch-up: a head committed mid-run is never certified"
fi
git -C "$kcwork" checkout -q main
rm -f "${TMP}/kcmid-once"
rm -f "$(git -C "$kcwork" rev-parse --absolute-git-dir)/joharness-finish-cert" "$kccu_ran"

# --- LEVEL at the end of the run: the base moves while the suites run -------
# chrsctl/gx #1553: level was measured once, before a long local-check, and
# the merge landed base commits no check ran on. The check here pushes one
# disjoint commit to origin/main mid-run, as another session's merge would:
# finish re-fetches after the suites and reds OUTRUN; merged in, CATCH-UP.
kcle_clone="${TMP}/kcle-clone"
kcle_once="${TMP}/kcle-once"
git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
git clone -q -b main "$kcorigin" "$kcle_clone" 2>/dev/null
git -C "$kcle_clone" config user.email t@example.invalid
git -C "$kcle_clone" config user.name t
git -C "$kcwork" checkout -qb kcle main
printf 'if [ ! -e %q ]; then : >%q; printf e >%q/docs-e.txt; git -C %q add docs-e.txt; git -C %q commit -qm "main: lands mid-run"; git -C %q push -q origin HEAD:main; fi\nexit 0\n' \
  "$kcle_once" "$kcle_once" "$kcle_clone" "$kcle_clone" "$kcle_clone" "$kcle_clone" \
  >"${kcwork}/local-check"
commit_all "$kcwork" "kcle: a check the base outruns"
git -C "$kcwork" push -qu origin kcle 2>/dev/null
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "level: a base that moved mid-run is BEHIND at the end" \
  "BEHIND       1 commit(s) behind origin/main at end of run" "$out"
expect "level: and this run's green is IN REACH (one commit, a catch-up next)" \
  "IN REACH     a green run at" "$out"
refute "level: so it is not OUTRUN" "OUTRUN       a green run at" "$out"
expect "level: and finish is red" "finish: FAIL" "$out"
refute "level: never a pass" "finish: pass" "$out"
git -C "$kcwork" fetch -q origin main 2>/dev/null
git -C "$kcwork" merge -q --no-edit origin/main >/dev/null 2>&1
git -C "$kcwork" push -q origin HEAD 2>/dev/null
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "level: merged in, the next finish is a CATCH-UP" \
  "CATCH-UP     HEAD = certified" "$out"
expect "level: a still base prints the end-of-run level" \
  "level        0 behind origin/main at end of run (fetched just now)" "$out"
expect "level: and passes" "finish: pass" "$out"
git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
git -C "$kcwork" rm -q docs-e.txt
commit_all "$kcwork" "main: drop the level fixture"
git -C "$kcwork" push -q origin main 2>/dev/null
rm -rf "$kcle_clone" "$kcle_once"
# HEAD moved mid-run to a commit behind an UNMOVED base: still behind at the
# end, still red (verifier r1).
# The behind commit carries the same check, or NO CHECK reds first.
git -C "$kcwork" checkout -qb kcle2 main
printf 'if [ ! -e %q ]; then : >%q; git -C %q checkout -q --detach kcle2-old; fi\nexit 0\n' \
  "$kcle_once" "$kcle_once" "$kcwork" >"${kcwork}/local-check"
git -C "$kcwork" stash -q -u
git -C "$kcwork" checkout -q --detach main~1
git -C "$kcwork" stash pop -q
commit_all "$kcwork" "kcle2-old: the same check, one behind the base"
git -C "$kcwork" tag kcle2-old
git -C "$kcwork" checkout -q kcle2
git -C "$kcwork" checkout kcle2-old -- local-check
commit_all "$kcwork" "kcle2: a check that moves HEAD behind the base"
git -C "$kcwork" push -qu origin kcle2 2>/dev/null
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "level: HEAD moved behind a still base is BEHIND at the end" \
  "BEHIND       1 commit(s) behind origin/main at end of run" "$out"
expect "level: and that finish is red" "finish: FAIL" "$out"
git -C "$kcwork" checkout -q main
git -C "$kcwork" tag -d kcle2-old >/dev/null
rm -f "$kcle_once"
rm -f "$(git -C "$kcwork" rev-parse --absolute-git-dir)/joharness-finish-cert" \
  "$(git -C "$kcwork" rev-parse --absolute-git-dir)/joharness-finish-green"

# --- OUTRUN: which BEHIND refusal a STARVED count may count ------------------
# chrsctl/gx #1495: a manager counted three BEHIND refusals as "outrun" when
# no run on the branch was ever green, and blocked a human on it. The
# refusal says which case it is: OUTRUN only when a green run (full or
# CATCH-UP) covers this head, the base merged in at most since.
ko_gitdir="$(git -C "$kcwork" rev-parse --absolute-git-dir)"
ko_flag="${TMP}/ko-flag"
ko_outrun="OUTRUN       a green run at"
ko_main() { # <file>: one commit on origin/main, pushed; back on kco
  git -C "$kcwork" checkout -q main
  git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
  printf 'x\n' >>"${kcwork}/$1"
  commit_all "$kcwork" "main: $1"
  git -C "$kcwork" push -q origin main 2>/dev/null
  git -C "$kcwork" checkout -q kco
}
ko_sync() { # merge origin/main into kco, push
  git -C "$kcwork" fetch -q origin main 2>/dev/null
  git -C "$kcwork" merge -q --no-edit origin/main >/dev/null 2>&1
  git -C "$kcwork" push -q origin HEAD 2>/dev/null
}
rm -f "${ko_gitdir}/joharness-finish-cert" "${ko_gitdir}/joharness-finish-green"
printf '0\n' >"$ko_flag"
git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
git -C "$kcwork" checkout -qb kco main
# shellcheck disable=SC2016  # the fixture's check expands it, not this shell
printf 'exit "$(cat %q)"\n' "$ko_flag" >"${kcwork}/local-check"
commit_all "$kcwork" "kco: a check a flag turns red"
git -C "$kcwork" push -qu origin kco 2>/dev/null

# No run ever on this branch.
ko_main docs-o1.txt
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "outrun: a branch with no run is NOT OUTRUN" "NOT OUTRUN   no green run covers this head" "$out"
refute "outrun: and never OUTRUN" "$ko_outrun" "$out"

# A full green, then the base moves: the case STARVED counts.
ko_sync
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "outrun: the full run is green" "finish: pass" "$out"
ko_main docs-o2.txt
out="$(JOHARNESS_CATCHUP_COMMITS=0 JOHARNESS_CHECKS=local kc_finish)"
expect "outrun: a green head the base outran past the bound is OUTRUN" "$ko_outrun" "$out"
expect "outrun: and the line says it counts" "(counts as finish behind" "$out"
# And which refusal it is, not "past the bound or no certificate" (gx,
# 2026-12-02: read as the bound when local-check itself had changed).
expect "outrun: the line names catch-up switched off" \
  "catch-up is off (JOHARNESS_CATCHUP_COMMITS=0)" "$out"
expect "outrun: the refusal still runs nothing" "ci and verify NOT run" "$out"
# Inside the bound the same refusal is IN REACH: the next lap is a catch-up
# or retest, so a STARVED count skips it (chrsctl/gx #1696 blocked on an
# outrun 15 commits behind, inside its bound).
ko_reach="IN REACH     a green run at"
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "outrun: inside JOHARNESS_CATCHUP_COMMITS it is IN REACH" "$ko_reach" "$out"
expect "outrun: IN REACH names the count and the bound" \
  "1 first-parent commit(s)" "$out"
expect "outrun: IN REACH is not a finish behind" "not a finish behind" "$out"
refute "outrun: IN REACH is never OUTRUN" "$ko_outrun" "$out"
expect "outrun: IN REACH is still red" "finish: FAIL" "$out"

# The base merged in with no run since, then moved again: still that green.
ko_sync
ko_main docs-o3.txt
out="$(JOHARNESS_CATCHUP_COMMITS=0 JOHARNESS_CHECKS=local kc_finish)"
expect "outrun: base merged in since the green is OUTRUN" "$ko_outrun" "$out"
out="$(JOHARNESS_CATCHUP_COMMITS=1 JOHARNESS_CHECKS=local kc_finish)"
expect "outrun: two first-parent commits past a bound of 1 is OUTRUN" "$ko_outrun" "$out"
expect "outrun: and names the count over the bound" \
  "2 first-parent commit(s), over JOHARNESS_CATCHUP_COMMITS=1" "$out"
refute "outrun: and never IN REACH" "$ko_reach" "$out"
out="$(JOHARNESS_CATCHUP_COMMITS=2 JOHARNESS_CHECKS=local kc_finish)"
expect "outrun: two first-parent commits inside a bound of 2 is IN REACH" "$ko_reach" "$out"
# A merged pull request of two commits is ONE first-parent commit: 3 since
# the certificate, 4 commits. A bound of 3 is IN REACH only when the reach
# test counts first-parent commits, as checks_catch_up does (verifier r4).
git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
git -C "$kcwork" checkout -qb ko-pr main
printf 'p\n' >>"${kcwork}/docs-o3.txt"
commit_all "$kcwork" "pr: one"
printf 'q\n' >>"${kcwork}/docs-o3.txt"
commit_all "$kcwork" "pr: two"
git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --no-ff -m "main: merge ko-pr" ko-pr >/dev/null 2>&1
git -C "$kcwork" push -q origin main 2>/dev/null
git -C "$kcwork" checkout -q kco
git -C "$kcwork" branch -qD ko-pr
out="$(JOHARNESS_CATCHUP_COMMITS=3 JOHARNESS_CHECKS=local kc_finish)"
expect "outrun: a 2-commit pull request counts once toward IN REACH" "$ko_reach" "$out"
expect "outrun: and IN REACH names 3 first-parent commits" "3 first-parent commit(s)" "$out"

# A CATCH-UP whose ci goes red: the certificate stays, the green does not.
git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
mkdir -p "${kcwork}/.agents/scripts"
printf '#!/usr/bin/env bash\nif [ 1 = 1 ; then\n' >"${kcwork}/.agents/scripts/ko-broken.sh"
commit_all "$kcwork" "main: a script that does not parse"
git -C "$kcwork" push -q origin main 2>/dev/null
git -C "$kcwork" checkout -q kco
ko_sync
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "outrun: the fixture's catch-up runs" "CATCH-UP     HEAD = certified" "$out"
expect "outrun: and its ci is red" "ci: FAILED" "$out"
ko_main docs-o4.txt
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "outrun: a red CATCH-UP is NOT OUTRUN" "NOT OUTRUN   no green run covers this head" "$out"
refute "outrun: a red CATCH-UP is never OUTRUN" "$ko_outrun" "$out"

# A green CATCH-UP, then a commit of the branch's own no run saw.
git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
git -C "$kcwork" rm -q .agents/scripts/ko-broken.sh
commit_all "$kcwork" "main: drop the broken script"
git -C "$kcwork" push -q origin main 2>/dev/null
git -C "$kcwork" checkout -q kco
ko_sync
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "outrun: the fixed catch-up is green" "finish: pass" "$out"
printf 'own\n' >"${kcwork}/docs-own-o.txt"
commit_all "$kcwork" "kco: own work no run saw"
git -C "$kcwork" push -q origin kco 2>/dev/null
ko_main docs-o5.txt
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "outrun: own commits since the green are NOT OUTRUN" "NOT OUTRUN   no green run covers this head" "$out"
refute "outrun: own commits since the green are never OUTRUN" "$ko_outrun" "$out"

# A full run that ends red.
ko_sync
printf '1\n' >"$ko_flag"
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "outrun: the full run is red" "local-check: FAILED" "$out"
ko_main docs-o6.txt
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "outrun: a red full run is NOT OUTRUN" "NOT OUTRUN   no green run covers this head" "$out"
refute "outrun: a red full run is never OUTRUN" "$ko_outrun" "$out"

# Another branch's green in the same worktree is not this head's.
printf '0\n' >"$ko_flag"
git -C "$kcwork" checkout -qb kco2 origin/main
printf 'exit 0\n' >"${kcwork}/local-check"
commit_all "$kcwork" "kco2: another line of work"
git -C "$kcwork" push -qu origin kco2 2>/dev/null
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "outrun: the other branch is green" "finish: pass" "$out"
git -C "$kcwork" checkout -q kco
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "outrun: another branch's green is NOT OUTRUN" "NOT OUTRUN   no green run covers this head" "$out"
refute "outrun: another branch's green is never OUTRUN" "$ko_outrun" "$out"

git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
git -C "$kcwork" rm -q docs-o1.txt docs-o2.txt docs-o3.txt docs-o4.txt docs-o5.txt docs-o6.txt
commit_all "$kcwork" "main: drop the outrun fixture"
git -C "$kcwork" push -q origin main 2>/dev/null

# Inside the bound, but the base changed local-check: the next finish is
# the full run whatever the count, so the outrun is OUTRUN, never IN REACH.
# A reach test of the bound alone looped full runs uncounted (verifier r1).
git -C "$kcwork" checkout -qb kco3 main
printf 'own\n' >"${kcwork}/docs-own-o3.txt"
printf 'exit 0\n' >"${kcwork}/local-check"
commit_all "$kcwork" "kco3: own work"
git -C "$kcwork" push -qu origin kco3 2>/dev/null
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "outrun: the kco3 full run is green" "finish: pass" "$out"
git -C "$kcwork" checkout -q main
ko_lc_had=0
[ ! -e "${kcwork}/local-check" ] || { ko_lc_had=1; cp "${kcwork}/local-check" "${TMP}/ko-lc"; }
printf 'exit 0\n# base moved it\n' >"${kcwork}/local-check"
commit_all "$kcwork" "main: change local-check"
git -C "$kcwork" push -q origin main 2>/dev/null
git -C "$kcwork" checkout -q kco3
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "outrun: base changed local-check inside the bound is OUTRUN" "$ko_outrun" "$out"
refute "outrun: and never IN REACH" "$ko_reach" "$out"
git -C "$kcwork" checkout -q main
if [ "$ko_lc_had" = 1 ]; then cp "${TMP}/ko-lc" "${kcwork}/local-check"; else git -C "$kcwork" rm -q local-check; fi
commit_all "$kcwork" "main: restore local-check"
git -C "$kcwork" push -q origin main 2>/dev/null
rm -f "${ko_gitdir}/joharness-finish-cert" "${ko_gitdir}/joharness-finish-green" "$ko_flag"

# --- SCOPED: a local-check green that certifies nothing ----------------------
# chrsctl/gx #1499: a local-check re-running only the suites the both-sides
# paths feed is a real green for this head, but certified it becomes what the
# next CATCH-UP carries from, and scoped runs chain with no full run under
# them. The check touches "$JOHARNESS_LOCAL_CHECK_SCOPED" to say so. One
# committed check; a flag file outside the tree turns scoping on.
ks_gitdir="$(git -C "$kcwork" rev-parse --absolute-git-dir)"
ks_cert="${ks_gitdir}/joharness-finish-cert"
ks_flag="${TMP}/ks-flag"
ks_scoped="SCOPED — this green certifies nothing"
ks_main() { # <file>: one commit on origin/main, pushed; back on kcs
  git -C "$kcwork" checkout -q main
  git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
  printf 'x\n' >>"${kcwork}/$1"
  commit_all "$kcwork" "main: $1"
  git -C "$kcwork" push -q origin main 2>/dev/null
  git -C "$kcwork" checkout -q kcs
}
rm -f "$ks_cert" "${ks_gitdir}/joharness-finish-green" "${ks_gitdir}/joharness-local-check-scoped"
printf '0\n' >"$ks_flag"
git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
git -C "$kcwork" checkout -qb kcs main
# shellcheck disable=SC2016  # the fixture's check expands it, not this shell
printf 'f="$(cat %q)"; [ "$f" = 0 ] || touch "$JOHARNESS_LOCAL_CHECK_SCOPED"; [ "$f" != 2 ]\n' \
  "$ks_flag" >"${kcwork}/local-check"
commit_all "$kcwork" "kcs: a check a flag scopes"
git -C "$kcwork" push -qu origin kcs 2>/dev/null

# 3. A check that does not touch the marker: certified, as before.
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "scoped: an unscoped green passes" "finish: pass" "$out"
refute "scoped: an unscoped green prints no SCOPED" "$ks_scoped" "$out"
if [ -e "$ks_cert" ] && grep -qx "head=$(git -C "$kcwork" rev-parse HEAD)" "$ks_cert"; then
  pass "scoped: an unscoped green writes the certificate"
else
  fail "scoped: an unscoped green writes the certificate"
fi

# 1 and 2. The check touches the marker after that certified full green:
# a pass, SCOPED, and no certificate afterwards, the old one included.
printf '1\n' >"$ks_flag"
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "scoped: a scoped green passes" "finish: pass" "$out"
expect "scoped: a scoped green prints SCOPED" "local-check: pass, ${ks_scoped}" "$out"
if [ -e "$ks_cert" ]; then
  fail "scoped: a scoped green leaves no certificate, the earlier one included"
else
  pass "scoped: a scoped green leaves no certificate, the earlier one included"
fi
if [ -e "${ks_gitdir}/joharness-local-check-scoped" ]; then
  fail "scoped: the marker is removed after the run"
else
  pass "scoped: the marker is removed after the run"
fi

# A red run that touched the marker: red, and the marker gone with it.
printf '2\n' >"$ks_flag"
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "scoped: a red scoped run is red" "local-check: FAILED" "$out"
if [ -e "${ks_gitdir}/joharness-local-check-scoped" ]; then
  fail "scoped: a red run removes the marker too"
else
  pass "scoped: a red run removes the marker too"
fi
printf '1\n' >"$ks_flag"
JOHARNESS_CHECKS=local kc_finish >/dev/null

# 5. Scoped green, then the base moves: a green the base outran, OUTRUN.
ks_main docs-s1.txt
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "scoped: a scoped green the base outran is OUTRUN" \
  "OUTRUN       a green run at" "$out"
refute "scoped: and never NOT OUTRUN" "NOT OUTRUN" "$out"
git -C "$kcwork" fetch -q origin main 2>/dev/null
git -C "$kcwork" merge -q --no-edit origin/main >/dev/null 2>&1
git -C "$kcwork" push -q origin HEAD 2>/dev/null

# 4. A stale marker from an earlier run, then a check that does not touch
# it: the marker says nothing about this run, so certified, no SCOPED.
printf '0\n' >"$ks_flag"
: >"${ks_gitdir}/joharness-local-check-scoped"
out="$(JOHARNESS_CHECKS=local kc_finish)"
expect "scoped: a stale marker does not scope a green" "finish: pass" "$out"
refute "scoped: a stale marker prints no SCOPED" "$ks_scoped" "$out"
if [ -e "$ks_cert" ] && grep -qx "head=$(git -C "$kcwork" rev-parse HEAD)" "$ks_cert"; then
  pass "scoped: a stale marker does not stop the certificate"
else
  fail "scoped: a stale marker does not stop the certificate"
fi

git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
git -C "$kcwork" rm -q docs-s1.txt
commit_all "$kcwork" "main: drop the scoped fixture"
git -C "$kcwork" push -q origin main 2>/dev/null
rm -f "$ks_cert" "${ks_gitdir}/joharness-finish-green" \
  "${ks_gitdir}/joharness-local-check-scoped" "$ks_flag"

# --- RETEST: the finish loop retests what a merge of the base could change --
# chrsctl/gx: a path changed on both sides, or a hand-resolved conflict (a
# criterion renumber), sent every lap back to the ~33-minute full run. A
# head descending from the certified one, inside the CATCH-UP refusals, now
# hands local-check the retest set R = (branch ∩ base) ∪ conflicted ∪
# resolved, measured from the certified head every time. The fixture's
# check records what it was handed; a flag file makes it scope.
kr_gitdir="$(git -C "$kcwork" rev-parse --absolute-git-dir)"
kr_cert="${kr_gitdir}/joharness-finish-cert"
kr_file="${kr_gitdir}/joharness-retest-paths"
kr_rec="${TMP}/kr-rec"
kr_flag="${TMP}/kr-flag"
kr_main() { # <file> <line no> <text>: edit one line on origin/main, pushed; back on <branch $4>
  git -C "$kcwork" checkout -q main
  git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
  if [ -e "${kcwork}/$1" ]; then
    sed -i "$2s/.*/$3/" "${kcwork}/$1"
  else
    printf '%s\n' "$3" >"${kcwork}/$1"
  fi
  commit_all "$kcwork" "main: $1"
  git -C "$kcwork" push -q origin main 2>/dev/null
  git -C "$kcwork" checkout -q "$4"
}
kr_sync() { # merge origin/main in, push; non-zero on a conflict left open
  git -C "$kcwork" fetch -q origin main 2>/dev/null
  git -C "$kcwork" merge -q --no-edit origin/main >/dev/null 2>&1 || return 1
  git -C "$kcwork" push -q origin HEAD 2>/dev/null
}
kr_run() { # finish, with the record of the check's last run cleared first
  rm -f "$kr_rec" "${kr_rec}.paths"
  JOHARNESS_CHECKS=local kc_finish
}
kr_paths() { { tr '\n' ' ' <"${kr_rec}.paths"; } 2>/dev/null; }
kr_certhead() { sed -n 's/^head=//p' "$kr_cert" 2>/dev/null; }
kr_green="${kr_gitdir}/joharness-retest-green"
rm -f "$kr_cert" "${kr_gitdir}/joharness-finish-green" "$kr_file" "$kr_green"
printf '0\n' >"$kr_flag"
git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
for f in kr-a.txt kr-b.txt kr-c.txt; do seq 1 10 >"${kcwork}/${f}"; done
commit_all "$kcwork" "main: files the retest fixture edits"
git -C "$kcwork" push -q origin main 2>/dev/null
git -C "$kcwork" checkout -qb kcr main
# shellcheck disable=SC2016  # the fixture's check expands these, not this shell
printf '{ printf "paths=%%s\\n" "${JOHARNESS_RETEST_PATHS-unset}"; printf "from=%%s\\n" "${JOHARNESS_RETEST_FROM-unset}"; } >%q\n[ -z "${JOHARNESS_RETEST_PATHS:-}" ] || cp "$JOHARNESS_RETEST_PATHS" %q\n[ "$(cat %q)" = 0 ] || touch "$JOHARNESS_LOCAL_CHECK_SCOPED"\nexit 0\n' \
  "$kr_rec" "${kr_rec}.paths" "$kr_flag" >"${kcwork}/local-check"
sed -i '1s/.*/one/' "${kcwork}/kr-a.txt" "${kcwork}/kr-b.txt"
seq 1 10 >"${kcwork}/kr-e.txt"
commit_all "$kcwork" "kcr: own edits, a file only it has, and a recording check"
git -C "$kcwork" push -qu origin kcr 2>/dev/null
out="$(kr_run)"
expect "retest: 0. the first run is full and green" \
  "finish: pass (ci and verify ran here, local-check too" "$out"
kr_h0="$(git -C "$kcwork" rev-parse HEAD)"
expect "retest: 0. and certifies its head" "$kr_h0" "$(kr_certhead)"

# 1. A clean merge with one shared path, scoped by the check.
printf '1\n' >"$kr_flag"
kr_main kr-a.txt 10 TEN kcr
kr_sync
out="$(kr_run)"
expect "retest: 1. a clean shared path is a RETEST" \
  "RETEST       HEAD = certified ${kr_h0:0:9} + 1 commit(s) (0 first-parent merge(s)) of origin/main, 1 path(s) to retest, first kr-a.txt" "$out"
expect "retest: 1. the file holds that path" "kr-a.txt " "$(kr_paths)"
expect "retest: 1. FROM is the certified head" "from=${kr_h0}" "$(cat "$kr_rec" 2>/dev/null)"
expect "retest: 1. PATHS names the file in the git dir" "paths=${kr_file}" "$(cat "$kr_rec" 2>/dev/null)"
expect "retest: 1. a scoped retest green says so" \
  "local-check retested from ${kr_h0:0:9} (RETEST)" "$out"
# 10. A scoped RETEST keeps the certificate: the chain stands on it.
expect "retest: 10. the certificate still names the certified head" "$kr_h0" "$(kr_certhead)"

# 11. A green scoped RETEST is remembered for its chain.
kr_h1r="$(git -C "$kcwork" rev-parse HEAD)"
expect "retest: 11. a green scoped retest records its head" \
  "head=${kr_h1r}" "$(cat "$kr_green" 2>/dev/null)"
expect "retest: 11. and the certified head it chains from" \
  "from=${kr_h0}" "$(cat "$kr_green" 2>/dev/null)"

# 7. A second RETEST still measures from the certified head, but a shared
# path the last green retest ran as both sides still hold it is carried:
# kr-a.txt is unchanged on the base since and on HEAD since (chrsctl/gx
# #1990: one such path re-ran every suite, lap after lap).
kr_main kr-b.txt 10 TEN kcr
kr_sync
out="$(kr_run)"
expect "retest: 7. a second merge is a RETEST from the same head" \
  "RETEST       HEAD = certified ${kr_h0:0:9} + 2 commit(s)" "$out"
expect "retest: 7. it names what it carried, and from where" \
  "1 path(s) to retest (1 carried from green retest ${kr_h1r:0:9})" "$out"
expect "retest: 7. its set is the new shared path alone" "kr-b.txt " "$(kr_paths)"
expect "retest: 7. FROM is still the certified head" "from=${kr_h0}" "$(cat "$kr_rec" 2>/dev/null)"
expect "retest: 7. and the certificate still names it" "$kr_h0" "$(kr_certhead)"

# 12. The base changes a carried path again: it is retested.
kr_main kr-a.txt 9 NINE kcr
kr_sync
out="$(kr_run)"
expect "retest: 12. a path the base changed again is back in the set" \
  "kr-a.txt " "$(kr_paths)"
refute "retest: 12. and kr-b.txt, untouched since the last green, is carried" \
  "kr-b.txt" "$(kr_paths)"

# 13. Each green scoped retest moves the record to its own head.
kr_h12="$(git -C "$kcwork" rev-parse HEAD)"
expect "retest: 13. the green file names the last green retest" \
  "head=${kr_h12}" "$(cat "$kr_green" 2>/dev/null)"

# 2. A conflicted merge resolved by hand in the conflicted file only: a
# renumber's shape.
kr_main kr-a.txt 1 MAIN kcr
if kr_sync; then
  fail "retest: 2. the fixture merge conflicts"
else
  pass "retest: 2. the fixture merge conflicts"
fi
{ printf 'one-MAIN\n'; seq 2 9; printf 'TEN\n'; } >"${kcwork}/kr-a.txt"
# A renumber also edits the branch's own files, which the base never touched:
# only the resolved term puts such a path in the set.
sed -i '3s/.*/THREE/' "${kcwork}/kr-e.txt"
git -C "$kcwork" add kr-a.txt kr-e.txt
git -C "$kcwork" commit -qm "kcr: merge origin/main, renumbered by hand" --no-edit
git -C "$kcwork" push -q origin HEAD 2>/dev/null
out="$(kr_run)"
expect "retest: 2. a hand-resolved conflict is a RETEST" \
  "RETEST       HEAD = certified ${kr_h0:0:9} + 4 commit(s)" "$out"
expect "retest: 2. the resolved file is in the set" "kr-a.txt" "$(kr_paths)"
expect "retest: 2. a branch-only path the resolution edited is in the set" \
  "kr-e.txt" "$(kr_paths)"

if [ -e "$kr_green" ]; then
  pass "retest: 14. the green-retest record stands before the full run"
else
  fail "retest: 14. the green-retest record stands before the full run"
fi
# 3. The same, plus an edit to a path neither side changed: the full run,
# naming it. Neither variable reaches the check, not even one the caller set.
printf '0\n' >"$kr_flag"
sed -i '5s/.*/FIVE/' "${kcwork}/kr-c.txt"
commit_all "$kcwork" "kcr: an edit outside both sides"
git -C "$kcwork" push -q origin HEAD 2>/dev/null
kr_main kr-b.txt 9 NINE kcr
kr_sync
rm -f "$kr_rec"
out="$(JOHARNESS_RETEST_PATHS=/leaked JOHARNESS_RETEST_FROM=leaked JOHARNESS_CHECKS=local kc_finish)"
expect "retest: 3. a path outside both sides is the full run, named" \
  "no catch-up: HEAD changed kr-c.txt, which neither side nor the merge did" "$out"
refute "retest: 3. and no RETEST" "RETEST       HEAD" "$out"
expect "retest: 3. PATHS is unset on a full run" "paths=unset" "$(cat "$kr_rec" 2>/dev/null)"
expect "retest: 3. FROM is unset on a full run" "from=unset" "$(cat "$kr_rec" 2>/dev/null)"
kr_h1="$(git -C "$kcwork" rev-parse HEAD)"
expect "retest: 3. the full green certifies the new head" "$kr_h1" "$(kr_certhead)"
if [ -e "$kr_green" ]; then
  fail "retest: 14. a full run removes the chain's green-retest record"
else
  pass "retest: 14. a full run removes the chain's green-retest record"
fi

# 6. A RETEST whose check ignores the variables runs in full: its green
# certifies the merged head.
kr_main kr-b.txt 8 EIGHT kcr
kr_sync
out="$(kr_run)"
expect "retest: 6. a shared path is a RETEST" "RETEST       HEAD = certified ${kr_h1:0:9}" "$out"
expect "retest: 6. an unscoped retest green certifies the merged head" \
  "$(git -C "$kcwork" rev-parse HEAD)" "$(kr_certhead)"
expect "retest: 6. and the verdict says local-check ran" \
  "finish: pass (ci and verify ran here, local-check too" "$out"

# 5. Past JOHARNESS_CATCHUP_COMMITS with a non-empty set: the full run.
kr_main kr-b.txt 7 SEVEN kcr
kr_sync
out="$(JOHARNESS_CATCHUP_COMMITS=0 kr_run)"
expect "retest: 5. over the bound is the full run, named" \
  "1 commit(s) (0 first-parent merge(s)) of origin/main since: 1 first-parent commit(s), over JOHARNESS_CATCHUP_COMMITS=0" "$out"
refute "retest: 5. and no RETEST" "RETEST       HEAD" "$out"
expect "retest: 5. its check ran unscoped" "paths=unset" "$(cat "$kr_rec" 2>/dev/null)"

# 8. A commit of the branch's own after the green, base unmoved: the full
# run, never a RETEST of it.
sed -i '1s/.*/uno/' "${kcwork}/kr-b.txt"
commit_all "$kcwork" "kcr: more own work"
git -C "$kcwork" push -q origin HEAD 2>/dev/null
out="$(kr_run)"
expect "retest: 8. an unmoved base is the full run, named" \
  "origin/main has not moved since, so this head carries commits of its own" "$out"
refute "retest: 8. and no RETEST" "RETEST       HEAD" "$out"

# 4. A clean disjoint merge is CATCH-UP as before: the check does not run,
# and a stale retest file from an earlier run is gone.
kr_main kr-d.txt 1 d kcr
kr_sync
printf 'stale\n' >"$kr_file"
out="$(kr_run)"
expect "retest: 4. a disjoint merge is CATCH-UP" "CATCH-UP     HEAD = certified" "$out"
refute "retest: 4. and no RETEST" "RETEST       HEAD" "$out"
if [ -e "$kr_rec" ] || [ -e "$kr_file" ]; then
  fail "retest: 4. no check ran and no retest file is left"
else
  pass "retest: 4. no check ran and no retest file is left"
fi

# 9. A certificate whose base the certified head never contained (handed in,
# or written by an older finish): the base side runs from merge-base(head,
# base), so a commit between it and the recorded base still counts.
git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
seq 1 10 >"${kcwork}/kr9.txt"
commit_all "$kcwork" "main: a file case 9 edits"
git -C "$kcwork" push -q origin main 2>/dev/null
git -C "$kcwork" checkout -qb kcr9 main
git -C "$kcwork" show kcr:local-check >"${kcwork}/local-check"
sed -i '1s/.*/one/' "${kcwork}/kr9.txt"
commit_all "$kcwork" "kcr9: own edit"
git -C "$kcwork" push -qu origin kcr9 2>/dev/null
kr9_h0="$(git -C "$kcwork" rev-parse HEAD)"
kr_main kr9.txt 10 TEN kcr9
kr9_cb="$(git -C "$kcwork" rev-parse origin/main)"
kr_main kr9-y.txt 1 y kcr9
kr_sync
printf 'head=%s\nbase=%s\n' "$kr9_h0" "$kr9_cb" >"$kr_cert"
printf '1\n' >"$kr_flag"
out="$(kr_run)"
expect "retest: 9. a change before the recorded base is still a RETEST" \
  "RETEST       HEAD = certified ${kr9_h0:0:9}" "$out"
expect "retest: 9. its path is in the set" "kr9.txt " "$(kr_paths)"

# Renames. A branch whose numbered record the base took the number of
# renumbers it after the merge (0390 -> 0391): only a rename whose source
# either side changed and which only renumbers it joins the known paths.
kr_rn() { # <branch> <number>: branch adds kr-<n>-x.txt, certified; base adds kr-<n>-y.txt, merged
  git -C "$kcwork" checkout -q main
  git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
  git -C "$kcwork" checkout -qb "$1" main
  git -C "$kcwork" show kcr:local-check >"${kcwork}/local-check"
  printf 'x\n' >"${kcwork}/kr-$2-x.txt"
  commit_all "$kcwork" "$1: its record $2"
  git -C "$kcwork" push -qu origin "$1" 2>/dev/null
  printf '0\n' >"$kr_flag"
  kr_run >/dev/null
  kr_main "kr-$2-y.txt" 1 y "$1"
  kr_sync
}
kr_rn_commit() { # <message>: commit everything, push
  git -C "$kcwork" add -A
  git -C "$kcwork" commit -qm "$1"
  git -C "$kcwork" push -q origin HEAD 2>/dev/null
}

# (i) The renumber alone: a RETEST, its destination in the set.
kr_rn kcrn1 0390
kr_rn1_h0="$(git -C "$kcwork" rev-parse HEAD^1)"
git -C "$kcwork" mv kr-0390-x.txt kr-0391-x.txt
kr_rn_commit "kcrn1: renumber 0390 to 0391"
printf '1\n' >"$kr_flag"
out="$(kr_run)"
printf '0\n' >"$kr_flag"
expect "retest: rename i. a renumbering rename is a RETEST" \
  "RETEST       HEAD = certified ${kr_rn1_h0:0:9}" "$out"
expect "retest: rename i. the destination is in the set" "kr-0391-x.txt" "$(kr_paths)"

# (ii) The same rename plus an edit to a path neither side changed.
kr_rn kcrn2 0490
git -C "$kcwork" mv kr-0490-x.txt kr-0491-x.txt
sed -i '5s/.*/FIVE/' "${kcwork}/kr-c.txt"
kr_rn_commit "kcrn2: renumber, and an edit outside both sides"
out="$(kr_run)"
expect "retest: rename ii. an edit beside the rename is still the full run, named" \
  "no catch-up: HEAD changed kr-c.txt, which neither side nor the merge did" "$out"
refute "retest: rename ii. and no RETEST" "RETEST       HEAD" "$out"

# (iii) A rename that changes more than digits: the full run, naming it.
kr_rn kcrn3 0590
git -C "$kcwork" mv kr-0590-x.txt kr-0591-z.txt
kr_rn_commit "kcrn3: rename to another name"
out="$(kr_run)"
expect "retest: rename iii. a rename beyond digits is the full run, named" \
  "no catch-up: HEAD changed kr-0591-z.txt, which neither side nor the merge did" "$out"
refute "retest: rename iii. and no RETEST" "RETEST       HEAD" "$out"

# (iv) A new file after the merge, no rename: the full run, naming it.
kr_rn kcrn4 0690
printf 'x\n' >"${kcwork}/kr-0691-x.txt"
kr_rn_commit "kcrn4: a new file"
out="$(kr_run)"
expect "retest: rename iv. an added file is the full run, named" \
  "no catch-up: HEAD changed kr-0691-x.txt, which neither side nor the merge did" "$out"
refute "retest: rename iv. and no RETEST" "RETEST       HEAD" "$out"

# (v) A renumber into another directory: the full run, naming it. The
# directory is one main tracks: a new one reds finish at map first.
kr_rn kcrn5 0790
git -C "$kcwork" mv kr-0790-x.txt .agents/harness/kr-0791-x.txt
kr_rn_commit "kcrn5: renumber into another directory"
out="$(kr_run)"
expect "retest: rename v. a renumber into another directory is the full run, named" \
  "no catch-up: HEAD changed .agents/harness/kr-0791-x.txt, which neither side nor the merge did" "$out"
refute "retest: rename v. and no RETEST" "RETEST       HEAD" "$out"

git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
git -C "$kcwork" rm -q kr-a.txt kr-b.txt kr-c.txt kr-d.txt kr9.txt kr9-y.txt \
  kr-0390-y.txt kr-0490-y.txt kr-0590-y.txt kr-0690-y.txt kr-0790-y.txt
commit_all "$kcwork" "main: drop the retest fixture"
git -C "$kcwork" push -q origin main 2>/dev/null
rm -f "$kr_cert" "${kr_gitdir}/joharness-finish-green" "$kr_file" \
  "$kr_rec" "${kr_rec}.paths" "$kr_flag"

# --- RESUME: a timed-out run hands its greens to the next run on its head ---
# chrsctl/gx: two 5400 s local-check runs each timed out with 16-17 suites
# green and 0 red, and every next finish re-ran them all. A timed-out run
# with no red keeps the units it reported green; the next run on the SAME
# head gets them in JOHARNESS_RESUME_GREENS, and its green is SCOPED by the
# harness, so a skipped unit never reaches a certificate. The fixture's
# check records what it was handed; a flag file picks what it does.
ku_gitdir="$(git -C "$kcwork" rev-parse --absolute-git-dir)"
ku_cert="${ku_gitdir}/joharness-finish-cert"
ku_keep="${ku_gitdir}/joharness-local-check-resume"
ku_rec="${TMP}/ku-rec"
ku_flag="${TMP}/ku-flag"
ku_run() { # <mode>: finish with the check in that mode, bound 1 s on a slow mode
  printf '%s\n' "$1" >"$ku_flag"
  rm -f "$ku_rec"
  case "$1" in
    slow*) JOHARNESS_LOCAL_CHECK_MINUTES=0 JOHARNESS_CHECKS=local kc_finish ;;
    *) JOHARNESS_CHECKS=local kc_finish ;;
  esac
}
ku_handed() { tr '\n' ' ' <"$ku_rec" 2>/dev/null; }
rm -f "$ku_cert" "${ku_gitdir}/joharness-finish-green" "$ku_keep"
git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
git -C "$kcwork" checkout -qb kcu main
cat >"${kcwork}/local-check" <<EOF
m="\$(cat '${ku_flag}')"
{ printf 'greens=%s\n' "\${JOHARNESS_RESUME_GREENS-unset}"
  [ -z "\${JOHARNESS_RESUME_GREENS:-}" ] || cat "\$JOHARNESS_RESUME_GREENS"; } >'${ku_rec}'
case "\$m" in
  slow) printf 'green suite a\ngreen suite b\n' >>"\$JOHARNESS_LOCAL_CHECK_UNITS"; sleep 30 ;;
  slow2) printf 'green suite c\n' >>"\$JOHARNESS_LOCAL_CHECK_UNITS"; sleep 30 ;;
  slowred) printf 'green suite a\nred suite b\n' >>"\$JOHARNESS_LOCAL_CHECK_UNITS"; sleep 30 ;;
esac
exit 0
EOF
commit_all "$kcwork" "kcu: a check that reports its units"
git -C "$kcwork" push -qu origin kcu 2>/dev/null

# 1. Timeout with greens, no red: kept, and the next run on the same head
# is handed them; its green is SCOPED with no certificate, though the
# check never touched the marker.
out="$(ku_run slow)"
expect "resume: a timed-out run is still red" "FAILED — timeout after 1s" "$out"
expect "resume: a timeout with greens and no red keeps them" \
  "RESUME: kept 2 green unit(s) for the next run on" "$out"
expect "resume: the run that times out was handed nothing" "greens=unset " "$(ku_handed)"
# 2. A resumed run that times out again keeps the union.
out="$(ku_run slow2)"
expect "resume: the same head is handed the kept units" \
  "greens=${ku_gitdir}/joharness-resume-greens suite a suite b " "$(ku_handed)"
expect "resume: a resumed timeout keeps handed and new greens" \
  "RESUME: kept 3 green unit(s)" "$out"
out="$(ku_run pass)"
expect "resume: and the next run is handed all three" \
  "greens=${ku_gitdir}/joharness-resume-greens suite a suite b suite c " "$(ku_handed)"
expect "resume: a resumed green passes" "finish: pass" "$out"
expect "resume: a resumed green is SCOPED by the harness" \
  "local-check: pass, SCOPED (resumed: handed 3 green unit(s))" "$out"
if [ -e "$ku_cert" ]; then
  fail "resume: a resumed green writes no certificate"
else
  pass "resume: a resumed green writes no certificate"
fi
# A run that ended consumed them.
out="$(ku_run pass)"
expect "resume: a run that ended hands nothing on" "greens=unset " "$(ku_handed)"
if [ -e "$ku_cert" ]; then
  pass "resume: the unhanded full green after it certifies"
else
  fail "resume: the unhanded full green after it certifies"
fi

# 3. Timeout with greens, then a new commit: another head, nothing handed.
ku_run slow >/dev/null || :
printf 'x\n' >"${kcwork}/ku-new.txt"
commit_all "$kcwork" "kcu: a new commit"
git -C "$kcwork" push -q origin kcu 2>/dev/null
out="$(ku_run pass)"
expect "resume: a new commit is handed nothing" "greens=unset " "$(ku_handed)"
refute "resume: and its green is not SCOPED" "SCOPED" "$out"
if [ -e "$ku_keep" ]; then
  fail "resume: and the kept file is gone"
else
  pass "resume: and the kept file is gone"
fi

# 4. A red in the timed-out run: nothing kept, the next run handed nothing.
out="$(ku_run slowred)"
expect "resume: a timeout with a red keeps nothing" \
  "RESUME: nothing kept — the check reported red: suite b" "$out"
out="$(ku_run pass)"
expect "resume: after a red the next run is handed nothing" "greens=unset " "$(ku_handed)"

# 5. A stale kept file in the caller's environment leaks no variable.
out="$(JOHARNESS_RESUME_GREENS=/nonexistent ku_run pass)"
expect "resume: a caller's variable does not leak into the check" "greens=unset " "$(ku_handed)"

git -C "$kcwork" checkout -q main
rm -f "$ku_cert" "${ku_gitdir}/joharness-finish-green" "$ku_keep" "$ku_rec" "$ku_flag"

# --- RESUME ACROSS: kept greens survive a merge of the base ------------------
# A base that moves during a timed-out run makes the next finish refuse
# BEHIND; the merge that follows was another head, so the greens were dropped
# where the hand-off is needed most (plan-checker r1 on
# local-check-keeps-greens). HEAD = the kept head merged clean with the base,
# inside JOHARNESS_CATCHUP_COMMITS from the tip the timed-out run pinned:
# no shared path = JOHARNESS_RESUME_GREENS; a shared path = the retest pair,
# under names a same-head check does not read. Anything else drops them.
kv_main() { # <file> <line>: one commit on origin/main, pushed
  git -C "$kcwork" checkout -q main
  git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
  printf '%s\n' "$2" >>"${kcwork}/$1"
  commit_all "$kcwork" "main: $1"
  git -C "$kcwork" push -q origin main 2>/dev/null
  git -C "$kcwork" checkout -q kcv
}
kv_sync() { # merge origin/main into kcv, push
  git -C "$kcwork" fetch -q origin main 2>/dev/null
  git -C "$kcwork" merge -q --no-edit origin/main >/dev/null 2>&1
  git -C "$kcwork" push -q origin HEAD 2>/dev/null
}
kv_cert() { # <name>: a resumed run wrote no certificate
  if [ -e "$ku_cert" ]; then fail "$1"; else pass "$1"; fi
}
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
seq 1 10 >"${kcwork}/kv-shared.txt"
commit_all "$kcwork" "main: a file both sides may touch"
git -C "$kcwork" push -q origin main 2>/dev/null
git -C "$kcwork" checkout -qb kcv main
cat >"${kcwork}/local-check" <<EOF
m="\$(cat '${ku_flag}')"
{ printf 'greens=%s\n' "\${JOHARNESS_RESUME_GREENS-unset}"
  [ -z "\${JOHARNESS_RESUME_GREENS:-}" ] || cat "\$JOHARNESS_RESUME_GREENS"
  printf 'rgreens=%s\n' "\${JOHARNESS_RESUME_RETEST_GREENS-unset}"
  [ -z "\${JOHARNESS_RESUME_RETEST_GREENS:-}" ] || cat "\$JOHARNESS_RESUME_RETEST_GREENS"
  printf 'rpaths=%s\n' "\${JOHARNESS_RESUME_RETEST_PATHS-unset}"
  [ -z "\${JOHARNESS_RESUME_RETEST_PATHS:-}" ] || cat "\$JOHARNESS_RESUME_RETEST_PATHS"; } >'${ku_rec}'
case "\$m" in
  slow) printf 'green suite a\ngreen suite b\n' >>"\$JOHARNESS_LOCAL_CHECK_UNITS"; sleep 30 ;;
  slow2) printf 'green suite c\n' >>"\$JOHARNESS_LOCAL_CHECK_UNITS"; sleep 30 ;;
esac
exit 0
EOF
sed -i '1s/.*/one/' "${kcwork}/kv-shared.txt"
commit_all "$kcwork" "kcv: own work and a check that records the resume variables"
git -C "$kcwork" push -qu origin kcv 2>/dev/null
kv_r="${ku_gitdir}/joharness-resume-retest-greens"
kv_p="${ku_gitdir}/joharness-resume-retest-paths"

# A. CATCH-UP shape: the base moved on a path the branch never touched.
ku_run slow >/dev/null || :
kv_main kv-a.txt a
kv_sync
out="$(ku_run pass)"
expect "resume across: a clean merge of the base hands the kept greens" \
  "greens=${ku_gitdir}/joharness-resume-greens suite a suite b rgreens=unset rpaths=unset " "$(ku_handed)"
expect "resume across: and names the merge it carried them across" \
  "carried across a clean merge of origin/main: CATCH-UP shape, 1 first-parent commit(s)" "$out"
expect "resume across: a carried green is SCOPED by the harness" \
  "local-check: pass, SCOPED (resumed: handed 2 green unit(s))" "$out"
kv_cert "resume across: a carried green writes no certificate"

# B. RETEST shape: the base changed a path the branch changed too, merged
# clean. The check gets the retest pair, never JOHARNESS_RESUME_GREENS, and
# a timeout keeps only what it reported green again.
ku_run slow >/dev/null || :
kv_main kv-shared.txt eleven
kv_sync
out="$(ku_run slow2)"
expect "resume across: a shared path hands the retest pair, not JOHARNESS_RESUME_GREENS" \
  "greens=unset rgreens=${kv_r} suite a suite b rpaths=${kv_p} kv-shared.txt " "$(ku_handed)"
expect "resume across: and names the paths the merge could have changed" \
  "JOHARNESS_RESUME_RETEST_PATHS=${kv_p} (1 path(s)" "$out"
expect "resume across: a retest-shape timeout keeps only what the check reported" \
  "RESUME: kept 1 green unit(s)" "$out"
out="$(ku_run pass)"
expect "resume across: so the same head after it is handed that unit alone" \
  "greens=${ku_gitdir}/joharness-resume-greens suite c rgreens=unset" "$(ku_handed)"
kv_cert "resume across: a retest-shape run writes no certificate"

# C. Over the bound: dropped, said, and the full run is not SCOPED.
ku_run slow >/dev/null || :
kv_main kv-b.txt b
kv_main kv-c.txt c
kv_sync
out="$(JOHARNESS_CATCHUP_COMMITS=1 ku_run pass)"
expect "resume across: over the bound hands nothing" \
  "greens=unset rgreens=unset rpaths=unset " "$(ku_handed)"
expect "resume across: and says why the kept units dropped" \
  "kept unit(s) from" "$out"
expect "resume across: the reason is the bound" \
  "over JOHARNESS_CATCHUP_COMMITS=1" "$out"
refute "resume across: and the run over the bound is not SCOPED" "SCOPED" "$out"

# D. An own commit after the merge: another head, dropped, said.
ku_run slow >/dev/null || :
kv_main kv-d.txt d
kv_sync
printf 'own\n' >"${kcwork}/kv-own.txt"
commit_all "$kcwork" "kcv: own commit after the merge"
git -C "$kcwork" push -q origin kcv 2>/dev/null
out="$(ku_run pass)"
expect "resume across: an own commit after the merge hands nothing" \
  "greens=unset rgreens=unset rpaths=unset " "$(ku_handed)"
expect "resume across: and names the stray path" \
  "HEAD changed kv-own.txt, which neither side nor the merge did" "$out"

# E. A chain: a run handed greens across one merge times out again; the
# bound still counts from the base the oldest carried green stands on.
ku_run slow >/dev/null || :
kv_main kv-e.txt e
kv_sync
ku_run slow >/dev/null || :
kv_main kv-f.txt f
kv_sync
out="$(JOHARNESS_CATCHUP_COMMITS=1 ku_run pass)"
expect "resume across: a chain counts the bound from the oldest kept base" \
  "over JOHARNESS_CATCHUP_COMMITS=1" "$out"
expect "resume across: so the second merge of a chain over the bound hands nothing" \
  "greens=unset rgreens=unset rpaths=unset " "$(ku_handed)"

# F. A chain, then an own commit on a path the branch changed, the base
# unmoved: no merge since the last run, so nothing crosses (verifier r19).
ku_run slow >/dev/null || :
kv_main kv-g.txt g
kv_sync
ku_run slow >/dev/null || :
sed -i '2s/.*/two/' "${kcwork}/kv-shared.txt"
commit_all "$kcwork" "kcv: own commit, base unmoved"
git -C "$kcwork" push -q origin kcv 2>/dev/null
out="$(ku_run pass)"
expect "resume across: after a chain, an own commit with the base unmoved hands nothing" \
  "greens=unset rgreens=unset rpaths=unset " "$(ku_handed)"
expect "resume across: and says the base has not moved since the last run" \
  "origin/main has not moved since" "$out"

git -C "$kcwork" checkout -q main
rm -f "$ku_cert" "${ku_gitdir}/joharness-finish-green" "$ku_keep" "$ku_rec" "$ku_flag"

# --- COVERS=BRANCH: a scoped green that ran all the branch feeds roots a chain
# chrsctl/gx: a local-check that runs only the suites the branch's own paths
# feed certified nothing, so each base merge repeated them all. The marker
# holding exactly `covers=branch` and `scope=<suites>` certifies the head on a
# full-run lap, and finish asks `local-check --scope` before it carries or
# narrows from that certificate. The fixture's check records each call and
# what it was handed; two files outside the tree say what it does, and
# kb-map.txt, in the tree, is the path-to-suite mapping.
kb_gitdir="$(git -C "$kcwork" rev-parse --absolute-git-dir)"
kb_cert="${kb_gitdir}/joharness-finish-cert"
kb_rec="${TMP}/kb-rec"
kb_body="${TMP}/kb-body"
kb_scope="${TMP}/kb-scope"
kb_by=" (branch's suites)"
kb_later="certified for a later CATCH-UP or RETEST"
kb_changed="no catch-up: the suites this branch feeds changed since, or could not be read"
# shellcheck disable=SC2016  # the fixture's check expands these, not this shell
{
  kb_cover='printf "covers=branch\nscope=%s\n" "$(cat kb-map.txt)" >"$JOHARNESS_LOCAL_CHECK_SCOPED"'
  kb_answer='cat kb-map.txt'
}
kb_on_main() { # <message> <command>: one commit on origin/main, pushed; back on kcb
  git -C "$kcwork" checkout -q main
  git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
  (cd "$kcwork" && eval "$2")
  commit_all "$kcwork" "main: $1"
  git -C "$kcwork" push -q origin main 2>/dev/null
  git -C "$kcwork" checkout -q kcb
}
kb_sync() { # merge origin/main into kcb, push
  git -C "$kcwork" fetch -q origin main 2>/dev/null
  git -C "$kcwork" merge -q --no-edit origin/main >/dev/null 2>&1
  git -C "$kcwork" push -q origin HEAD 2>/dev/null
}
kb_run() { # <body>: finish with the check doing that, its record cleared first
  printf '%s\n' "$1" >"$kb_body"
  rm -f "$kb_rec" "${kb_rec}.paths"
  JOHARNESS_CHECKS=local kc_finish
}
kb_head() { git -C "$kcwork" rev-parse HEAD; }
kb_calls() { sed -n 's/^call=//p' "$kb_rec" 2>/dev/null | tr '\n' ' '; }
kb_is() { # <name> <want> <got>: equal, whole
  if [ "$2" = "$3" ]; then pass "$1"; else fail "$1" "want: $2; got: $3"; fi
}
kb_rooted() { # <name>: precondition, the certificate covers the branch
  expect "covers: $1: the certificate it starts from covers the branch" \
    "covers=branch" "$(cat "$kb_cert" 2>/dev/null)"
  kb_from="$(sed -n 's/^head=//p' "$kb_cert" 2>/dev/null)"
  cp "$kb_cert" "${TMP}/kb-cert-before" 2>/dev/null
}
kb_full() { # <name> <reason>: out is the full run, named, and the check ran
  expect "covers: $1 is the full run, named" \
    "full run     certified ${kb_from:0:9} found, $2" "$out"
  refute "covers: $1 is no CATCH-UP" "CATCH-UP     HEAD" "$out"
  refute "covers: $1 is no RETEST" "RETEST       HEAD" "$out"
  expect "covers: $1 runs the check" "run " "$(kb_calls)"
}
kb_nocert() { # <name>
  if [ -e "$kb_cert" ]; then fail "covers: $1 writes no certificate"; else pass "covers: $1 writes no certificate"; fi
  refute "covers: $1 says no certificate was written" "$kb_later" "$out"
}

rm -f "$kb_cert" "${kb_gitdir}/joharness-finish-green" "${kb_gitdir}/joharness-local-check-resume"
printf '%s\n' "$kb_answer" >"$kb_scope"
git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
kb_lc_had=0
[ ! -e "${kcwork}/local-check" ] || { kb_lc_had=1; cp "${kcwork}/local-check" "${TMP}/kb-lc"; }
cat >"${kcwork}/local-check" <<EOF
{ printf 'call=%s\n' "\${1:-run}"
  for v in JOHARNESS_RETEST_PATHS JOHARNESS_RETEST_FROM JOHARNESS_LOCAL_CHECK_UNITS \
    JOHARNESS_RESUME_GREENS JOHARNESS_RESUME_RETEST_GREENS JOHARNESS_RESUME_RETEST_PATHS \
    JOHARNESS_LOCAL_CHECK_SCOPED; do printf '%s %s\n' "\$v" "\${!v-unset}"; done; } >>'${kb_rec}'
if [ "\${1:-}" = --scope ]; then . '${kb_scope}'; exit; fi
[ -z "\${JOHARNESS_RETEST_PATHS:-}" ] || cp "\$JOHARNESS_RETEST_PATHS" '${kb_rec}.paths'
. '${kb_body}'
EOF
printf 'suite-a\n' >"${kcwork}/kb-map.txt"
seq 1 10 >"${kcwork}/kb-shared.txt"
commit_all "$kcwork" "main: the covers fixture"
git -C "$kcwork" push -q origin main 2>/dev/null
git -C "$kcwork" checkout -qb kcb main
sed -i '1s/.*/one/' "${kcwork}/kb-shared.txt"
commit_all "$kcwork" "kcb: own work"
git -C "$kcwork" push -qu origin kcb 2>/dev/null

# 1. The marker, green: certified, both lines in, and said.
out="$(kb_run "$kb_cover")"
expect "covers: 1. a green over all the branch feeds passes" "finish: pass" "$out"
expect "covers: 1. and says it covers the branch" "local-check: pass, SCOPED — covers this branch" "$out"
expect "covers: 1. and that it is certified" "${kb_later}: $(kb_head | cut -c1-9)${kb_by}" "$out"
kb_is "covers: 1. the certificate is the head, its base and the two lines" \
  "head=$(kb_head) base=$(git -C "$kcwork" rev-parse origin/main) covers=branch scope=suite-a " \
  "$(tr '\n' ' ' <"$kb_cert" 2>/dev/null)"
kb_is "covers: 1. a run with no certificate asks no --scope" "run " "$(kb_calls)"

# 2. The base moves on a disjoint path. The probe behind IN REACH asks
# nothing; merged in, --scope alone runs, and no variable leaks into it.
kb_rooted "2."
kb_on_main "a disjoint file" 'echo x >kb-d1.txt'
out="$(kb_run "$kb_cover")"
expect "covers: 2. the outrun is IN REACH, from the branch's suites" \
  "since certified ${kb_from:0:9}${kb_by}, within" "$out"
expect "covers: 2. and names the full run it can still end in" \
  "the full run only when the" "$out"
kb_is "covers: 2. the probe asks no --scope" "" "$(kb_calls)"
kb_sync
out="$(JOHARNESS_RETEST_PATHS=/leak JOHARNESS_RETEST_FROM=leak JOHARNESS_LOCAL_CHECK_UNITS=/leak \
  JOHARNESS_RESUME_GREENS=/leak JOHARNESS_RESUME_RETEST_GREENS=/leak \
  JOHARNESS_RESUME_RETEST_PATHS=/leak JOHARNESS_LOCAL_CHECK_SCOPED="${TMP}/kb-leak" kb_run "$kb_cover")"
expect "covers: 2. a disjoint merge is a CATCH-UP naming the branch's suites" \
  "CATCH-UP     HEAD = certified ${kb_from:0:9}${kb_by} + 1 commit(s)" "$out"
expect "covers: 2. and passes" "finish: pass" "$out"
kb_is "covers: 2. the check is asked --scope and never run" "--scope " "$(kb_calls)"
kb_is "covers: 2. --scope sees none of the 7 hand-off variables" "7" \
  "$(grep -c ' unset$' "$kb_rec" 2>/dev/null)"
if cmp -s "$kb_cert" "${TMP}/kb-cert-before"; then
  pass "covers: 2. the certificate is unchanged"
else
  fail "covers: 2. the certificate is unchanged"
fi
refute "covers: 2. a CATCH-UP does not say it certified" "$kb_later" "$out"

# 3. The base changed the mapping, not local-check, and nothing the branch
# touches: the suites the green ran are not the suites the branch feeds now.
kb_rooted "3."
kb_on_main "the mapping" 'echo "suite-a suite-b" >kb-map.txt'
kb_sync
out="$(kb_run "$kb_cover")"
kb_full "3. a changed mapping" "$kb_changed"
expect "covers: 3. and says --scope answered otherwise" "local-check --scope: exit 0, output not" "$out"
expect "covers: 3. the new certificate holds the new scope" "scope=suite-a suite-b" "$(cat "$kb_cert" 2>/dev/null)"

# 4. The same with a path changed on both sides: never a RETEST, and the
# check that runs is handed no retest set.
kb_rooted "4."
kb_on_main "the mapping and a shared path" 'echo suite-c >kb-map.txt; sed -i "10s/.*/ten/" kb-shared.txt'
kb_sync
out="$(kb_run "$kb_cover")"
kb_full "4. a changed mapping with a shared path" "$kb_changed"
expect "covers: 4. the check is handed no retest set" "JOHARNESS_RETEST_PATHS unset" \
  "$(sed -n '/^call=run/,$p' "$kb_rec" 2>/dev/null)"
expect "covers: 4. the old certificate is gone, the new one names this head" "head=$(kb_head)" "$(cat "$kb_cert" 2>/dev/null)"
expect "covers: 4. and the new scope" "scope=suite-c" "$(cat "$kb_cert" 2>/dev/null)"

# 5. --scope that cannot be read as that one line. The slow one is last: its
# full run shares the 1 s bound.
kb_n=0
while IFS='|' read -r kb_what kb_do <&3; do
  kb_n=$((kb_n + 1))
  [ "$kb_what" != slow ] || kb_mins=0
  kb_rooted "5. --scope ${kb_what}"
  kb_on_main "move ${kb_n}" "echo x >kb-m${kb_n}.txt"
  kb_sync
  printf '%s\n' "$kb_do" >"$kb_scope"
  out="$(JOHARNESS_LOCAL_CHECK_MINUTES="${kb_mins:-30}" kb_run "$kb_cover")"
  kb_full "5. --scope ${kb_what}" "$kb_changed"
  [ "$kb_what" != failing ] ||
    expect "covers: 5. a failing --scope is told from a changed one" "local-check --scope: exit 3" "$out"
done 3<<EOF
failing|${kb_answer}; exit 3
empty|:
of two lines|${kb_answer}; echo suite-z
warning on stderr|${kb_answer}; echo warn >&2
with no final newline|printf '%s' "\$(${kb_answer})"
slow|${kb_answer}; sleep 30
EOF
printf '%s\n' "$kb_answer" >"$kb_scope"
kb_run "$kb_cover" >/dev/null

# 6. A path changed on both sides, the same suites: RETEST, and its scoped
# green roots nothing, though the check wrote the two lines again.
kb_rooted "6."
kb_on_main "a shared path" 'sed -i "9s/.*/nine/" kb-shared.txt'
kb_sync
out="$(kb_run "$kb_cover")"
expect "covers: 6. a shared path is a RETEST naming the branch's suites" \
  "RETEST       HEAD = certified ${kb_from:0:9}${kb_by} + 1 commit(s)" "$out"
kb_is "covers: 6. the check gets that path" "kb-shared.txt" "$(cat "${kb_rec}.paths" 2>/dev/null)"
expect "covers: 6. its green certifies nothing" "local-check: pass, SCOPED — this green certifies nothing" "$out"
refute "covers: 6. and does not say it covers the branch" "covers this branch" "$out"
refute "covers: 6. nor that it certified" "$kb_later" "$out"
if cmp -s "$kb_cert" "${TMP}/kb-cert-before"; then
  pass "covers: 6. the certificate is unchanged"
else
  fail "covers: 6. the certificate is unchanged"
fi

# 7. An unscoped green after it is a full one, and nothing asks --scope of it.
kb_on_main "the shared path again" 'sed -i "8s/.*/eight/" kb-shared.txt'
kb_sync
out="$(kb_run :)"
expect "covers: 7. an unscoped RETEST green certifies its head" "head=$(kb_head)" "$(cat "$kb_cert" 2>/dev/null)"
refute "covers: 7. without covers=" "covers=" "$(cat "$kb_cert" 2>/dev/null)"
expect "covers: 7. and says so" "${kb_later}: $(kb_head | cut -c1-9)" "$out"
refute "covers: 7. not as the branch's suites" "${kb_later}: $(kb_head | cut -c1-9)${kb_by}" "$out"
kb_h7="$(kb_head)"
kb_on_main "disjoint after a full green" 'echo x >kb-d7.txt'
kb_sync
out="$(kb_run "$kb_cover")"
expect "covers: 7. a CATCH-UP from it is as before" "CATCH-UP     HEAD = certified ${kb_h7:0:9} + 1 commit(s)" "$out"
kb_is "covers: 7. and calls the check not at all" "" "$(kb_calls)"

# 8. Every other refusal stands.
rm -f "$kb_cert"
kb_run "$kb_cover" >/dev/null
kb_rooted "8. local-check changed"
kb_on_main "local-check" 'echo "# moved" >>local-check'
kb_sync
out="$(kb_run "$kb_cover")"
kb_full "8. local-check changed" "no catch-up: origin/main changed local-check itself since"
kb_rooted "8. the bound passed"
kb_on_main "one" 'echo x >kb-b1.txt'
kb_on_main "two" 'echo x >kb-b2.txt'
kb_sync
out="$(JOHARNESS_CATCHUP_COMMITS=1 kb_run "$kb_cover")"
kb_full "8. the bound passed" "no catch-up: 2 commit(s)"
expect "covers: 8. and roots a new chain" "head=$(kb_head)" "$(cat "$kb_cert" 2>/dev/null)"
kb_rooted "8. an own new path"
kb_on_main "three" 'echo x >kb-b3.txt'
kb_sync
echo own >"${kcwork}/kb-own.txt"
commit_all "$kcwork" "kcb: an own new path"
git -C "$kcwork" push -q origin kcb 2>/dev/null
out="$(kb_run "$kb_cover")"
kb_full "8. an own new path" "no catch-up: HEAD changed kb-own.txt, which neither side nor the merge did"
kb_rooted "8. a damaged certificate"
sed -i 's/^covers=branch$/covers=other/' "$kb_cert"
kb_on_main "four" 'echo x >kb-b4.txt'
kb_sync
out="$(kb_run "$kb_cover")"
kb_full "8. a damaged certificate" "$kb_changed"
expect "covers: 8. a damaged certificate is blamed, not --scope" "why: the certificate's covers=" "$out"

# 9. A marker that is not exactly the two lines means what an empty one does.
while IFS='|' read -r kb_what kb_fmt <&3; do
  rm -f "$kb_cert"
  out="$(kb_run "printf '${kb_fmt}' >\"\$JOHARNESS_LOCAL_CHECK_SCOPED\"")"
  expect "covers: 9. a marker ${kb_what} is a green" "finish: pass" "$out"
  expect "covers: 9. a marker ${kb_what} certifies nothing, and says so" \
    "local-check: pass, SCOPED — this green certifies nothing" "$out"
  kb_nocert "9. a marker ${kb_what}"
done 3<<'EOF'
that is empty|
with covers=other|covers=other\nscope=a\n
with no scope=|covers=branch\n
with an empty scope=|covers=branch\nscope=\n
with a third line|covers=branch\nscope=a\nmore\n
with a trailing blank line|covers=branch\nscope=a\n\n
with no final newline|covers=branch\nscope=a
with CR|covers=branch\r\nscope=a\r\n
with NUL|covers=branch\nscope=a\0\n
with a byte outside ASCII|covers=branch\nscope=\303\244\n
EOF

# 10. Runs that must not root: handed greens, red, a head committed mid-run,
# an end fetch that failed.
rm -f "$kb_cert"
# shellcheck disable=SC2016  # the fixture's check expands it, not this shell
JOHARNESS_LOCAL_CHECK_MINUTES=0 \
  kb_run 'echo "green suite a" >>"$JOHARNESS_LOCAL_CHECK_UNITS"; sleep 30' >/dev/null || :
out="$(kb_run "$kb_cover")"
expect "covers: 10. a resumed run is handed greens" \
  "JOHARNESS_RESUME_GREENS ${kb_gitdir}/joharness-resume-greens" "$(cat "$kb_rec" 2>/dev/null)"
expect "covers: 10. a resumed run certifies nothing, and says so" \
  "local-check: pass, SCOPED — this green certifies nothing" "$out"
kb_nocert "10. a resumed run"
# The other resumed shape: the base merged in over a shared path, so the
# greens come as JOHARNESS_RESUME_RETEST_GREENS.
# shellcheck disable=SC2016  # the fixture's check expands it, not this shell
JOHARNESS_LOCAL_CHECK_MINUTES=0 \
  kb_run 'echo "green suite a" >>"$JOHARNESS_LOCAL_CHECK_UNITS"; sleep 30' >/dev/null || :
kb_on_main "the shared path under a kept run" 'sed -i "7s/.*/seven/" kb-shared.txt'
kb_sync
out="$(kb_run "$kb_cover")"
expect "covers: 10. a retest-shape resumed run is handed greens" \
  "JOHARNESS_RESUME_RETEST_GREENS ${kb_gitdir}/joharness-resume-retest-greens" "$(cat "$kb_rec" 2>/dev/null)"
kb_nocert "10. a retest-shape resumed run"
# A marker a killed run left says nothing about this one.
printf 'covers=branch\nscope=stale\n' >"${kb_gitdir}/joharness-local-check-scoped"
kb_run : >/dev/null
expect "covers: 10. a stale marker leaves a full certificate" "head=$(kb_head)" "$(cat "$kb_cert" 2>/dev/null)"
refute "covers: 10. and no covers=" "covers=" "$(cat "$kb_cert" 2>/dev/null)"
rm -f "$kb_cert"
out="$(kb_run "${kb_cover}; exit 1")"
expect "covers: 10. a red run is red" "local-check: FAILED" "$out"
kb_nocert "10. a red run"
out="$(kb_run "${kb_cover}; git remote set-url origin '${TMP}/no-such-origin.git'")"
git -C "$kcwork" remote set-url origin "$kcorigin"
expect "covers: 10. a failed end fetch is UNMEASURED" "finish: UNMEASURED" "$out"
expect "covers: 10. a failed end fetch still ran the check green" "covers this branch" "$out"
kb_nocert "10. a failed end fetch"
out="$(kb_run "${kb_cover}; echo x >kb-mid.txt; git add kb-mid.txt; git commit -qm mid")"
expect "covers: 10. a head committed mid-run still ran the check green" "covers this branch" "$out"
kb_nocert "10. a head committed mid-run"

# 11. checks_scope_holds alone, its runner stubbed to answer `a` and record
# the bound: 60 s caps a longer local-check bound, and a covers= other than
# branch is refused though --scope agrees.
sed '$d' "${ROOT}/joharness.sh" >"${TMP}/kb-nomain.sh"
kb_holds() { # <covers value>: holds or refused, then the bound asked for
  printf 'head=x\nbase=y\ncovers=%s\nscope=a\n' "$1" >"${TMP}/kb-c"
  # shellcheck disable=SC2016  # the inner shell expands it
  JOHARNESS_LOCAL_CHECK_MINUTES=30 bash -c '. "$1" 2>/dev/null
    checks_bounded() { bound="$1"; echo a >"$2"; }
    if checks_scope_holds "$2"; then printf "holds %s" "$bound"; else printf "refused: %s" "$CHECKS_SCOPE_SAID"; fi' \
    _ "${TMP}/kb-nomain.sh" "${TMP}/kb-c" 2>&1
}
kb_is "covers: 11. --scope is bounded at 60 s under a 30 min local-check" "holds 60" "$(kb_holds branch)"
kb_is "covers: 11. a covers= other than branch is refused, the certificate named" \
  "refused: the certificate's covers= or scope= is unreadable" "$(kb_holds other)"

# checks_bounded's stop of its own watcher, on the same sourced copy. A TERM
# sent to a watcher just forked can be lost; the race is chance, so `kill`
# drops that one signal every time. The marker file proves it was dropped: a
# renamed variable reds here instead of passing. #929.
# shellcheck disable=SC2016  # the inner shell expands it
out="$(bash -c '. "$1" 2>/dev/null
  set +eu
  dropped="$2"
  kill() {
    if [ "$#" -eq 2 ] && [ "$1" = -TERM ] && [ "$2" = "${w:-}" ]; then
      echo "dropped stop" >>"$dropped"
    else
      command kill "$@"
    fi
  }
  t0=$SECONDS
  checks_bounded 5 "$3" true; rc=$?
  if [ $((SECONDS - t0)) -lt 4 ]; then at="at once"; else at="after $((SECONDS - t0))s"; fi
  printf "status %s, %s, %s" "$rc" "$at" "$(cat "$dropped" 2>&1)"' \
  _ "${TMP}/kb-nomain.sh" "${TMP}/kb-dropped" "${TMP}/kb-dropped.log" 2>/dev/null)"
kb_is "bounded: a lost stop of the watcher leaves the command its own status" \
  "status 0, at once, dropped stop" "$out"

# An abort leaves no file behind, whoever ends the watcher: the trap's stop;
# a signal to the whole group, which ends it before the trap gets there; or,
# the stop dropped as above, the done file alone (without it the watcher ends
# on its dead parent and leaves its timeout mark). 130 = the trap ran; 143 or
# 129 = the shell died before it was set. All start first, so the waits are
# shared; `set -m` gives each its own group.
kb_abort() { # <name> <drop|keep>: start one; its pid in kb_pid
  mkdir "${TMP}/kb-abort-$1"
  set -m
  # shellcheck disable=SC2016  # the inner shells expand it
  TMPDIR="${TMP}/kb-abort-$1" bash -c '. "$1" 2>/dev/null
    set +eu
    if [ "$4" = drop ]; then
      kill() { [ "$*" = "-TERM ${w:-}" ] || command kill "$@"; }
    fi
    checks_bounded 20 "$2" bash -c "echo >\"\$1\"; exec sleep 30" _ "$3"' \
    _ "${TMP}/kb-nomain.sh" "${TMP}/kb-abort-$1.log" "${TMP}/kb-abort-$1.ready" "$2" >/dev/null 2>&1 &
  kb_pid=$!
  set +m
}
kb_abort one keep; kb_one=$kb_pid
kb_abort term keep; kb_term=$kb_pid
kb_abort hup keep; kb_hup=$kb_pid
kb_abort lost drop; kb_lost=$kb_pid
for kb_n in one term hup lost; do
  for _ in $(seq 300); do [ ! -e "${TMP}/kb-abort-${kb_n}.ready" ] || break; sleep 0.1; done
done
# The check runs before its watcher is forked: give every fork a moment.
sleep 1
kill -TERM "$kb_one" "$kb_lost" 2>/dev/null
kill -TERM -- "-${kb_term}" 2>/dev/null
kill -HUP -- "-${kb_hup}" 2>/dev/null
if wait "$kb_one" 2>/dev/null; then kb_one=0; else kb_one=$?; fi
if wait "$kb_term" 2>/dev/null; then kb_term=0; else kb_term=$?; fi
if wait "$kb_hup" 2>/dev/null; then kb_hup=0; else kb_hup=$?; fi
if wait "$kb_lost" 2>/dev/null; then kb_lost=0; else kb_lost=$?; fi
sleep 3
kb_left() { find "${TMP}/kb-abort-$1" -type f; }
kb_is "bounded: an aborted run exits by its trap and leaves no file" \
  "status 130, left: " "status ${kb_one}, left: $(kb_left one)"
kb_is "bounded: a TERM to the whole group leaves no file" \
  "status 130, left: " "status ${kb_term}, left: $(kb_left term)"
# A suite started with HUP ignored (nohup) cannot trap it: bash never can.
if [ -n "$(bash -c 'trap -p HUP')" ]; then
  skip "bounded: a HUP to the whole group leaves no file" "HUP is ignored here"
else
  kb_is "bounded: a HUP to the whole group leaves no file" \
    "status 130, left: " "status ${kb_hup}, left: $(kb_left hup)"
fi
kb_is "bounded: an abort whose stop is lost still ends the watcher by its done file" \
  "status 130, left: " "status ${kb_lost}, left: $(kb_left lost)"

git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
if [ "$kb_lc_had" = 1 ]; then cp "${TMP}/kb-lc" "${kcwork}/local-check"; else git -C "$kcwork" rm -qf local-check; fi
git -C "$kcwork" rm -q 'kb-*.txt'
commit_all "$kcwork" "main: drop the covers fixture"
git -C "$kcwork" push -q origin main 2>/dev/null
rm -f "$kb_cert" "${kb_gitdir}/joharness-finish-green" "${kb_gitdir}/joharness-local-check-resume" \
  "$kb_rec" "${kb_rec}.paths" "$kb_body" "$kb_scope"

# --- SHADOW: a RETEST records what a reader would need, and acts on nothing --
# Issue 898: a shared path re-runs every suite it feeds, though another
# branch's registry entry usually touches one or none. JOHARNESS_RETEST_SHADOW=1
# writes what a reader needs to say which; the danger is a shadow path that
# turns a verdict or a certificate, so every knob-1 run is held against the
# same run with the knob off. The check lives on main: a branch that changes
# it is `forced:`.
kw_gitdir="$(git -C "$kcwork" rev-parse --absolute-git-dir)"
kw_cert="${kw_gitdir}/joharness-finish-cert"
kw_stem="${kw_gitdir}/joharness-shadow"
kw_body="${TMP}/kw-body"
kw_paths="${TMP}/kw-paths"
kw_ans="${TMP}/kw-answers"
kw_lc_had=0
kw_run() { # <knob> <body>: finish with the check doing that; sets kw_out, kw_rc
  printf '%s\n' "$2" >"$kw_body"
  rm -f "$kw_paths"
  kw_out="$(JOHARNESS_RETEST_SHADOW="$1" JOHARNESS_CHECKS=local kc_finish)"
  kw_rc=$?
}
kw_verdict() { printf '%s\n' "$kw_out" | grep '^finish: ' | grep -v 'progress: tail'; }
kw_join() { # <head> <answers file>: sets kw_out, kw_rc
  kw_out="$(cd "$kcwork" && CLAUDE_PROJECT_DIR="$kcwork" "${kcwork}/joharness.sh" retest-shadow "$1" "$2" 2>&1)"
  kw_rc=$?
}
kw_is() { # <name> <want> <got>: equal, whole
  if [ "$2" = "$3" ]; then pass "$1"; else fail "$1 (want: $2; got: $3)"; fi
}
kw_files() { find "$kw_gitdir" -maxdepth 1 -name 'joharness-shadow*' | wc -l | tr -d ' '; }
kw_on_main() { # <sed script> <file>: one commit on origin/main, merged into <branch $3>, pushed
  git -C "$kcwork" checkout -q main
  git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
  sed -i "$1" "${kcwork}/$2"
  commit_all "$kcwork" "main: $2"
  git -C "$kcwork" push -q origin main 2>/dev/null
  git -C "$kcwork" checkout -q "$3"
}
kw_sync() { # merge origin/main in, push; non-zero on a conflict left open
  git -C "$kcwork" merge -q --no-edit origin/main >/dev/null 2>&1 || return 1
  git -C "$kcwork" push -q origin HEAD 2>/dev/null
}
kw_state() { # <save|load>: the git-dir state a retest reads and leaves
  local f
  for f in joharness-finish-cert joharness-finish-green joharness-retest-green joharness-retest-paths; do
    if [ "$1" = save ]; then
      rm -f "${TMP}/kw-$f"
      [ ! -e "${kw_gitdir}/$f" ] || cp "${kw_gitdir}/$f" "${TMP}/kw-$f"
    else
      rm -f "${kw_gitdir:?}/$f"
      [ ! -e "${TMP}/kw-$f" ] || cp "${TMP}/kw-$f" "${kw_gitdir}/$f"
    fi
  done
}
# shellcheck disable=SC2016  # the fixture's check expands these, not this shell
kw_four='printf "green suite %s\n" a b c d >>"$JOHARNESS_LOCAL_CHECK_UNITS"'
# shellcheck disable=SC2016
kw_scoped='touch "$JOHARNESS_LOCAL_CHECK_SCOPED"; printf "green suite %s\n" a b >>"$JOHARNESS_LOCAL_CHECK_UNITS"'
# shellcheck disable=SC2016
kw_red='printf "green suite a\nred suite b\n" >>"$JOHARNESS_LOCAL_CHECK_UNITS"; exit 1'

rm -f "$kw_cert" "${kw_gitdir}/joharness-finish-green" "${kw_gitdir}/joharness-retest-green"
rm -rf "$kw_stem"*
git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
if [ -e "${kcwork}/local-check" ]; then
  kw_lc_had=1
  cp "${kcwork}/local-check" "${TMP}/kw-lc"
fi
cat >"${kcwork}/local-check" <<EOF
[ -z "\${JOHARNESS_RETEST_PATHS:-}" ] || cp "\$JOHARNESS_RETEST_PATHS" '${kw_paths}'
. '${kw_body}'
exit 0
EOF
seq 1 20 >"${kcwork}/kw-reg.txt"
seq 1 20 >"${kcwork}/kw-note.md"
commit_all "$kcwork" "main: a check that reports its units, and a registry"
git -C "$kcwork" push -q origin main 2>/dev/null
git -C "$kcwork" checkout -qb kcw main
sed -i '1s/.*/branch-row/' "${kcwork}/kw-reg.txt"
sed -i '1s/.*/branch-note/' "${kcwork}/kw-note.md"
commit_all "$kcwork" "kcw: a registry row and a note"
git -C "$kcwork" push -qu origin kcw 2>/dev/null

# 1. Knob off, through a certificate and a RETEST: nothing written, nothing said.
kw_run 0 "$kw_four"
expect "shadow: 1. knob off, the first run is green" "finish: pass" "$kw_out"
kw_is "shadow: 1. knob off, a certificate keeps no unit names" 0 "$(kw_files)"
kw_h0="$(git -C "$kcwork" rev-parse HEAD)"
kw_run 1 "$kw_four"
kw_is "shadow: 2. knob on, the certificate's unit names are kept under its head" \
  "head=${kw_h0} suite a suite b suite c suite d " "$(tr '\n' ' ' <"${kw_stem}-units" 2>/dev/null)"
refute "shadow: 2. a full run prints no SHADOW" "SHADOW" "$kw_out"
kw_on_main '20s/.*/base-row/' kw-reg.txt kcw
kw_sync
kw_h1="$(git -C "$kcwork" rev-parse HEAD)"
kw_rec="${kw_stem}-${kw_h1}-reconcile"
kw_state save
kw_run 0 "$kw_scoped"
kw_out0="$kw_out"; kw_rc0="$kw_rc"; kw_v0="$(kw_verdict)"
kw_p0="$(cat "$kw_paths" 2>/dev/null)"; kw_c0="$(cat "$kw_cert")"
expect "shadow: 3. knob off, a RETEST" "RETEST       HEAD = certified ${kw_h0:0:9}" "$kw_out"
refute "shadow: 3. knob off, no SHADOW line" "SHADOW" "$kw_out"
kw_is "shadow: 3. knob off, no shadow file but the names already there" 1 "$(kw_files)"

# 4. The same RETEST with the knob on: every gate output as it was.
kw_state load
kw_run 1 "$kw_scoped"
expect "shadow: 4. knob on, the SHADOW line names the reconcile file" \
  "SHADOW       for the retest reader: ${kw_rec}" "$kw_out"
expect "shadow: 4. and the page to follow" ".agents/docs/retest-shadow.md" "$kw_out"
refute "shadow: 4. never the results file" "-results" "$kw_out"
kw_is "shadow: 4. the exit code is the knob-off run's" "$kw_rc0" "$kw_rc"
kw_is "shadow: 4. so is the verdict line" "$kw_v0" "$(kw_verdict)"
expect "shadow: 4. and that verdict is a retest pass" "(RETEST)" "$kw_v0"
kw_is "shadow: 4. so is JOHARNESS_RETEST_PATHS" "$kw_p0" "$(cat "$kw_paths" 2>/dev/null)"
kw_is "shadow: 4. the set is the shared path" "kw-reg.txt" "$kw_p0"
kw_is "shadow: 4. so is the certificate" "$kw_c0" "$(cat "$kw_cert")"
kw_is "shadow: 4. every other line of the gate is the same" \
  "$(printf '%s\n' "$kw_out0" | grep -v -e elapsed -e 'progress: tail')" \
  "$(printf '%s\n' "$kw_out" | grep -v -e elapsed -e 'progress: tail' -e SHADOW -e 'retest-shadow.md')"
kw_text="$(cat "$kw_rec" 2>/dev/null)"
expect "shadow: 4. the reconcile file holds the branch's hunk" "+branch-row" "$kw_text"
expect "shadow: 4. and the base's" "+base-row" "$kw_text"
kw_is "shadow: 4. its header is the heads and the certificate's units" \
  "head ${kw_h1}|certified ${kw_h0}|unit suite a|unit suite b|unit suite c|unit suite d|" \
  "$(sed '/^$/,$d' "$kw_rec" 2>/dev/null | tr '\n' '|')"
kw_is "shadow: 4. the results file holds the run's units and its end" \
  "green suite a|green suite b|run green|" "$(tr '\n' '|' <"${kw_stem}-${kw_h1}-results" 2>/dev/null)"

# 5. A second run on the head, red: appended, and a unit red in any run is red.
kw_state load
kw_run 1 "$kw_red"
kw_is "shadow: 5. a red retest is still red" 1 "$kw_rc"
expect "shadow: 5. and prints SHADOW" "SHADOW       for the retest reader" "$kw_out"
kw_state load
kw_run 1 "$kw_scoped"
kw_is "shadow: 5. three runs, all kept" 3 "$(grep -c '^run ' "${kw_stem}-${kw_h1}-results" 2>/dev/null)"
printf 'CARRY\tsuite a\tkw-reg.txt @@ -17\nCARRY\tsuite b\tkw-reg.txt @@ -17\nCARRY\tsuite c\tkw-reg.txt\nADD\tsuite new\tkw-reg.txt\nCARRY suite d kw-reg.txt\nCARRY\tsuite z\tkw-reg.txt\n' >"$kw_ans"
kw_join "${kw_h1:0:9}" "$kw_ans"
kw_is "shadow: 6. wrong, not-run, unreadable and unanswered, each counted apart" \
  "retest-shadow: ${kw_h1:0:9} suite a CARRY green
retest-shadow: ${kw_h1:0:9} suite b CARRY red
retest-shadow: ${kw_h1:0:9} suite c CARRY not-run
retest-shadow: ${kw_h1:0:9} suite d RERUN not-run
retest-shadow: ${kw_h1:0:9} suite new ADD not-run
retest-shadow: ${kw_h1:0:9} total carry=3 judged=2 not-run=1 wrong=1 unreadable=1 red-unnamed=0" "$kw_out"
kw_is "shadow: 6. a wrong carry gates nothing: exit 0" 0 "$kw_rc"
# Unsure is RERUN: two answers that differ, no hunk cited, a word not known.
printf 'CARRY\tsuite a\tx\nRERUN\tsuite a\tx\nCARRY\tsuite b\t\nMAYBE\tsuite c\tx\n' >"$kw_ans"
kw_join "$kw_h1" "$kw_ans"
expect "shadow: 7. two answers that differ are RERUN" "suite a RERUN green" "$kw_out"
expect "shadow: 7. a carry citing nothing is RERUN" "suite b RERUN red" "$kw_out"
expect "shadow: 7. and neither counts as a carry" \
  "total carry=0 judged=0 not-run=0 wrong=0 unreadable=2 red-unnamed=0" "$kw_out"
: >"$kw_ans"
kw_join "$kw_h1" "$kw_ans"
expect "shadow: 7. no answer at all is RERUN" "suite b RERUN red" "$kw_out"
printf 'CARRY\tsuite a\tx\nADD\tsuite a\tx\n' >"$kw_ans"
kw_join "$kw_h1" "$kw_ans"
expect "shadow: 7. ADD on a certified unit asks for its rerun" "suite a RERUN green" "$kw_out"
refute "shadow: 7. and prints no second line for it" "suite a ADD" "$kw_out"
printf 'ADD\tx\033[31my\tz\n' >"$kw_ans"
kw_join "$kw_h1" "$kw_ans"
expect "shadow: 7. a control character never reaches the terminal" "x?[31my ADD" "$kw_out"
# shellcheck disable=SC2016
printf '```\nCARRY\tsuite a\tx\n```\n\nnothing\n' >"$kw_ans"
kw_join "$kw_h1" "$kw_ans"
expect "shadow: 7. a fence and the word nothing are no unreadable answer" \
  "total carry=1 judged=1 not-run=0 wrong=0 unreadable=0" "$kw_out"
# The short prefix is the real head's: only the form check refuses it.
for kw_bad in '../../x' 'HEAD' "${kw_h1:0:4}" '*'; do
  kw_join "$kw_bad" "$kw_ans"
  kw_is "shadow: 8. head '${kw_bad}' is refused" 1 "$kw_rc"
  expect "shadow: 8. head '${kw_bad}' is refused for its form" "usage: retest-shadow" "$kw_out"
done
kw_join 0000000 "$kw_ans"
expect "shadow: 8. a head with no reconcile file is refused" "no reconcile file for 0000000" "$kw_out"
for kw_which in results reconcile; do
  mv "${kw_stem}-${kw_h1}-${kw_which}" "${TMP}/kw-kept"
  : >"${kw_stem}-${kw_h1}-${kw_which}"
  kw_join "$kw_h1" "$kw_ans"
  kw_is "shadow: 8. an empty ${kw_which} file is refused" 1 "$kw_rc"
  refute "shadow: 8. an empty ${kw_which} file prints no total" "total" "$kw_out"
  mv "${TMP}/kw-kept" "${kw_stem}-${kw_h1}-${kw_which}"
done
kw_join "$kw_h1" "${TMP}/kw-none"
kw_is "shadow: 8. a missing answers file is refused" 1 "$kw_rc"

# 9. A base that moves again: the BEHIND refusal probes the merge not yet made,
# and what the gate captured stays.
kw_sum="$(cksum <"$kw_rec")"
kw_n="$(kw_files)"
kw_on_main '19s/.*/base-row-2/' kw-reg.txt kcw
kw_run 1 "$kw_scoped"
expect "shadow: 9. the probe ran" "IN REACH" "$kw_out"
kw_is "shadow: 9. a probe rewrites nothing" "$kw_sum" "$(cksum <"$kw_rec")"
kw_is "shadow: 9. and writes no file" "$kw_n" "$(kw_files)"

# 10. A shadow path that cannot be written, a directory at it (root ignores
# modes): said, and exit code, verdict and certificate are the knob-off run's.
kw_sync
kw_h2="$(git -C "$kcwork" rev-parse HEAD)"
kw_state save
kw_run 0 "$kw_scoped"
kw_rc0="$kw_rc"; kw_v0="$(kw_verdict)"; kw_c0="$(cat "$kw_cert")"
for kw_which in reconcile results; do
  mkdir "${kw_stem}-${kw_h2}-${kw_which}"
  kw_state load
  kw_run 1 "$kw_scoped"
  expect "shadow: 10. ${kw_which} not writable is said" "SHADOW unavailable" "$kw_out"
  refute "shadow: 10. ${kw_which}: and no reader is asked for" "for the retest reader" "$kw_out"
  refute "shadow: 10. ${kw_which}: no shell error leaks" "s a directory" "$kw_out"
  kw_is "shadow: 10. ${kw_which}: exit code and verdict as with the knob off" \
    "${kw_rc0} ${kw_v0}" "${kw_rc} $(kw_verdict)"
  kw_is "shadow: 10. ${kw_which}: certificate as with the knob off" "$kw_c0" "$(cat "$kw_cert")"
  rm -rf "${kw_stem:?}-${kw_h2}-${kw_which}"
done

# 11. A run that times out names no red unit: counted apart, or wrong=0 reads
# as proof.
kw_state load
printf 'CARRY\tsuite b\tx\n' >"$kw_ans"
# shellcheck disable=SC2016
JOHARNESS_LOCAL_CHECK_MINUTES=0 kw_run 1 'printf "green suite a\n" >>"$JOHARNESS_LOCAL_CHECK_UNITS"; sleep 30'
expect "shadow: 11. the run timed out" "FAILED — timeout after 1s" "$kw_out"
kw_join "$kw_h2" "$kw_ans"
expect "shadow: 11. a red run naming no unit is red-unnamed" \
  "total carry=1 judged=0 not-run=1 wrong=0 unreadable=0 red-unnamed=1" "$kw_out"
rm -f "${kw_gitdir}/joharness-local-check-resume"

kw_state load
# shellcheck disable=SC2016
kw_run 1 'printf "red suite new\n" >>"$JOHARNESS_LOCAL_CHECK_UNITS"; exit 1'
kw_join "$kw_h2" "$kw_ans"
expect "shadow: 11. a red unit nobody named still prints" "suite new NONE red" "$kw_out"

# 12. A hand-resolved path that is not *.md: every unit is RERUN.
kw_on_main '1s/.*/base-top/' kw-reg.txt kcw
if kw_sync; then
  fail "shadow: 12. the fixture merge conflicts"
else
  pass "shadow: 12. the fixture merge conflicts"
fi
{ printf 'base-top\nbranch-row\n'; seq 2 18; printf 'base-row-2\nbase-row\n'; } >"${kcwork}/kw-reg.txt"
git -C "$kcwork" add kw-reg.txt
git -C "$kcwork" commit -qm "kcw: merge origin/main by hand" --no-edit
git -C "$kcwork" push -q origin HEAD 2>/dev/null
kw_h3="$(git -C "$kcwork" rev-parse HEAD)"
kw_run 1 "$kw_scoped"
expect "shadow: 12. a hand-resolved registry is forced" "forced: all RERUN" \
  "$(sed '/^$/,$d' "${kw_stem}-${kw_h3}-reconcile" 2>/dev/null)"
printf 'CARRY\tsuite a\tx\nCARRY\tsuite b\tx\n' >"$kw_ans"
kw_join "$kw_h3" "$kw_ans"
expect "shadow: 12. a forced carry is RERUN" "suite a RERUN green" "$kw_out"
expect "shadow: 12. and no carry" "total carry=0 judged=0" "$kw_out"

# 13. A RETEST whose check ignores the paths certifies its own head: the names
# follow the certificate, and with the knob off the old ones go with it.
kw_state save
rm -f "${kw_gitdir}/joharness-retest-green"
# shellcheck disable=SC2016
kw_run 1 'printf "green suite new\n" >>"$JOHARNESS_LOCAL_CHECK_UNITS"'
kw_is "shadow: 13. an unscoped RETEST certifies its head" "head=${kw_h3}" "$(sed -n 1p "$kw_cert")"
kw_is "shadow: 13. and the names are that run's" "head=${kw_h3} suite new " \
  "$(tr '\n' ' ' <"${kw_stem}-units" 2>/dev/null)"
if [ -e "${kw_stem}-${kw_h3}-results" ]; then
  pass "shadow: 13. its own shadow files stay for the reader"
else
  fail "shadow: 13. its own shadow files stay for the reader"
fi
kw_state load
rm -f "${kw_gitdir}/joharness-retest-green"
kw_run 0 "$kw_four"
kw_is "shadow: 13. knob off, it certifies" "head=${kw_h3}" "$(sed -n 1p "$kw_cert")"
if [ -e "${kw_stem}-units" ]; then
  fail "shadow: 13. knob off, no certificate inherits another's names"
else
  pass "shadow: 13. knob off, no certificate inherits another's names"
fi

# 14. The knob on only after the certificate: no names, said in the file. A
# hand-resolved *.md is not forced.
kw_on_main '1s/.*/base-note/' kw-note.md kcw
if kw_sync; then
  fail "shadow: 14. the fixture merge conflicts"
else
  pass "shadow: 14. the fixture merge conflicts"
fi
{ printf 'base-note\nbranch-note\n'; seq 2 20; } >"${kcwork}/kw-note.md"
git -C "$kcwork" add kw-note.md
git -C "$kcwork" commit -qm "kcw: merge the note by hand" --no-edit
git -C "$kcwork" push -q origin HEAD 2>/dev/null
kw_h4="$(git -C "$kcwork" rev-parse HEAD)"
printf 'head=%s\nsuite stale\n' "$kw_h0" >"${kw_stem}-units"
kw_run 1 "$kw_scoped"
kw_is "shadow: 14. names of another head are none, and a *.md by hand is not forced" \
  "head ${kw_h4}|certified ${kw_h3}|units: none kept|" \
  "$(sed '/^$/,$d' "${kw_stem}-${kw_h4}-reconcile" 2>/dev/null | tr '\n' '|')"
expect "shadow: 14. the hand resolution is in the file" "+branch-note" \
  "$(sed -n '/^-- resolved by hand/,$p' "${kw_stem}-${kw_h4}-reconcile" 2>/dev/null)"

# 15. A full run, knob off, ends the chain and every file of it; a green that
# covers the branch is a certificate too, so it keeps names.
# shellcheck disable=SC2016
kw_covers='printf "covers=branch\nscope=a\n" >"$JOHARNESS_LOCAL_CHECK_SCOPED"; printf "green suite a\n" >>"$JOHARNESS_LOCAL_CHECK_UNITS"'
JOHARNESS_CATCHUP_COMMITS=0 kw_run 0 "$kw_four"
kw_is "shadow: 15. a full run removes every shadow file" 0 "$(kw_files)"
JOHARNESS_CATCHUP_COMMITS=0 kw_run 1 "$kw_covers"
expect "shadow: 15. a covers=branch green certifies" "covers=branch" "$(cat "$kw_cert")"
kw_is "shadow: 15. and keeps its names" "head=${kw_h4} suite a " \
  "$(tr '\n' ' ' <"${kw_stem}-units" 2>/dev/null)"
kw_run 1 "${kw_four}; git remote set-url origin '${TMP}/no-such-origin.git'"
git -C "$kcwork" remote set-url origin "$kcorigin"
expect "shadow: 15. a failed end fetch is UNMEASURED" "finish: UNMEASURED" "$kw_out"
kw_is "shadow: 15. and drops the names with the certificate" 0 "$(kw_files)"

# 16. checks_shadow_open alone: a branch that changed local-check is forced, a
# list too long for one pipe buffer still is, and a diff stops at 200 lines.
sed '$d' "${ROOT}/joharness.sh" >"${TMP}/kw-nomain.sh"
kw_open() { # <resolved> <branch paths> <retest path>: the reconcile file
  rm -rf "$kw_stem"*
  # shellcheck disable=SC2016  # the inner shell expands it
  CLAUDE_PROJECT_DIR="$kcwork" JOHARNESS_RETEST_SHADOW=1 bash -c '. "$1" 2>/dev/null
    checks_shadow_open "$2" "$3" HEAD HEAD "$4" "$5" "" "$6"; cat "$CHECKS_SHADOW"' \
    _ "${TMP}/kw-nomain.sh" "$kw_h4" "$(git -C "$kcwork" hash-object -t tree /dev/null)" "$1" "$2" "$3" 2>&1
}
expect "shadow: 16. a branch that changed local-check is forced" "forced: all RERUN" \
  "$(kw_open "" $'a.md\nlocal-check' kw-reg.txt | sed '/^$/,$d')"
refute "shadow: 16. one that did not is not" "forced:" \
  "$(kw_open "" $'a.md\nx/local-check' kw-reg.txt | sed '/^$/,$d')"
expect "shadow: 16. a long list of resolved paths is forced" "forced: all RERUN" \
  "$(kw_open "$(seq -f 'some/long/path/to/a/file-%g.txt' 1 2800)" "" kw-reg.txt | sed '/^$/,$d')"
git -C "$kcwork" checkout -q main
git -C "$kcwork" merge -q --ff-only origin/main 2>/dev/null
seq 1 300 >"${kcwork}/kw-long.txt"
commit_all "$kcwork" "main: a long file"
kw_h4="$(git -C "$kcwork" rev-parse HEAD)"
kw_text="$(kw_open "" "" kw-long.txt)"
expect "shadow: 16. a diff past 200 lines says TRUNCATED" "TRUNCATED at 200 lines" "$kw_text"
refute "shadow: 16. and stops" "+250" "$kw_text"

if [ "$kw_lc_had" = 1 ]; then cp "${TMP}/kw-lc" "${kcwork}/local-check"; else git -C "$kcwork" rm -qf local-check; fi
git -C "$kcwork" rm -q kw-reg.txt kw-note.md kw-long.txt
commit_all "$kcwork" "main: drop the shadow fixture"
git -C "$kcwork" push -q origin main 2>/dev/null
rm -rf "$kw_stem"* "$kw_cert" "${kw_gitdir}/joharness-finish-green" "${kw_gitdir}/joharness-retest-green" \
  "$kw_body" "$kw_paths" "$kw_ans"

# --- every run_check names a function check_call dispatches -----------------
# A function with no arm in check_call dies at run time with the
# registration message; this reds before that run.
kc_ran="$(grep -v '^[[:space:]]*#' "${ROOT}/joharness.sh" |
  grep -oE 'run_check +("[^"]+"|[^ ]+) +[A-Za-z_][A-Za-z0-9_]*' | awk '{print $NF}' | sort -u)"
kc_missing=""
for kc_fn in $kc_ran; do
  grep -qE "^    ${kc_fn}\) ${kc_fn} \"\\\$@\" ;;\$" "${ROOT}/joharness.sh" || kc_missing="${kc_missing} ${kc_fn}"
done
if [ -n "$kc_ran" ] && [ -z "$kc_missing" ]; then
  pass "every function run_check names is a case in check_call ($(printf '%s\n' "$kc_ran" | wc -l | tr -d ' '))"
else
  fail "run_check names functions check_call lacks:${kc_missing:- (none found: the scan matched nothing)}"
fi
# The script ends in `main "$@"; exit $?`; the copy without that line is
# sourceable.
sed '$d' "${ROOT}/joharness.sh" >"${TMP}/joharness-nomain.sh"
kc_out="$(ROOT="$kcwork" bash -c '. "$1" 2>/dev/null; run_check x not_a_check' _ "${TMP}/joharness-nomain.sh" 2>&1 | head -3)"
expect "an unregistered check name is refused" "is not a registered check" "$kc_out"
