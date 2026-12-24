# joharness.sh ci: churn — one selftest topic, sourced by ../selftest.sh in the
# order that file lists.
#
# Not runnable alone and not meant to be: the runner defines the
# assertion helpers, the counters and the shared fixtures, and sourcing
# is inlining — a topic that builds state a later topic reads behaves
# exactly as it did when they shared one file.
# shellcheck shell=bash

# --- entrypoint: the churn measure -----------------------------------------
# A scratch repo, not this one: `ci` shells out to ${ROOT}/.agents/harness/selftest.sh,
# which is this script — the scratch copy gets a stub so the suite does not
# re-enter itself. Assertions read the printed section only; the run's exit
# code belongs to shellcheck and the stub, not to churn (warning by design).
step "joharness.sh ci: churn"

corigin="${TMP}/churnorigin.git"
git init -q --bare "$corigin"
cwork="${TMP}/churnwork"
mkdir -p "${cwork}/.agents/harness" "${cwork}/.agents/env/none" "${cwork}/docs/handover"
cp "${ROOT}/joharness.sh" "${cwork}/joharness.sh"
printf '#!/usr/bin/env bash\nprintf "1 passed, 0 failed\\n"\nexit 0\n' >"${cwork}/.agents/harness/selftest.sh"
chmod +x "${cwork}/.agents/harness/selftest.sh" "${cwork}/joharness.sh"
git init -q "$cwork"
git -C "$cwork" symbolic-ref HEAD refs/heads/main
commit_all "$cwork" "scratch harness"
git -C "$cwork" remote add origin "$corigin"
git -C "$cwork" push -qu origin main

ci_churn() { CLAUDE_PROJECT_DIR="$cwork" JOHARNESS_CONF="${cwork}/joharness.conf" \
  "${cwork}/joharness.sh" ci 2>&1 | sed -n '/== churn/,/^$/p'; }

out="$(ci_churn)"
expect "base branch is not measurable" "not measurable here" "$out"

git -C "$cwork" checkout -qb hammering
for i in 1 2 3 4 5 6; do
  printf 'round %s\n' "$i" >>"${cwork}/hot file.txt"
  printf 'log %s\n' "$i" >>"${cwork}/docs/handover/hammer-ws.md"
  commit_all "$cwork" "harden per review round $i"
done
out="$(ci_churn)"
expect "churn names the hot file and count, space in the name whole" \
  "hot file.txt touched in 6 commits on this branch" "$out"
expect "churn cites the escalation rule" "review churn" "$out"
expect "the warning names the record form, not only the ceiling" \
  "trailer Churn-research: <path>: <requirement> vs <requirement>" "$out"
refute "workstream file commits are not the count" \
  "hammer-ws.md touched" "$out"

out="$(JOHARNESS_CHURN_THRESHOLD=9 ci_churn)"
expect "threshold override reports quiet" "quiet (max 6 commits per file)" "$out"

# The second tier: above the ceiling churn stops being a warning and fails ci,
# because the session inside the churn is the one that cannot call it. ci_churn
# drops the exit code (it pipes through sed), so run ci directly for the code.
# GITHUB_ACTIONS is cleared for the fixture run: on a runner without shellcheck
# (the Windows job) cmd_ci reds the gate for the missing tool, and every
# exit-code assertion here would read shellcheck, not churn. Cleared, the
# missing tool is a loud skip and the exit code belongs to the churn gate alone.
ci_rc() { CLAUDE_PROJECT_DIR="$cwork" JOHARNESS_CONF="${cwork}/joharness.conf" \
  GITHUB_ACTIONS='' "${cwork}/joharness.sh" ci >/dev/null 2>&1; }

# Default ceiling is 2x the threshold, so six commits stay a warning: ci green.
if ci_rc; then
  pass "warn-band churn keeps ci green"
else
  fail "warn-band churn keeps ci green"
fi

# Drop the ceiling onto the same branch: the warning becomes a hard stop.
out="$(JOHARNESS_CHURN_LIMIT=6 ci_churn)"
expect "ceiling turns churn into a hard stop, space in the name whole" \
  "hot file.txt rewritten in 6 commits on this branch (ceiling 6)" "$out"
if JOHARNESS_CHURN_LIMIT=6 ci_rc; then
  fail "churn at the ceiling fails ci"
else
  pass "churn at the ceiling fails ci"
fi

# The visible escape: ceiling=0 lifts the gate back to a warning, ci green.
out="$(JOHARNESS_CHURN_LIMIT=0 ci_churn)"
expect "ceiling=0 lifts the gate back to a warning" \
  "touched in 6 commits on this branch" "$out"
refute "ceiling=0 prints no hard-stop line" "rewritten in 6 commits" "$out"
if JOHARNESS_CHURN_LIMIT=0 ci_rc; then
  pass "ceiling=0 keeps ci green"
else
  fail "ceiling=0 keeps ci green"
fi

# The CONF sets them too, and means there what it means in `dispatch`.
# Environment-only was a trap the conf documented its way into: a human
# writing the escape into joharness.conf got a still-red ci.
printf 'JOHARNESS_ENV=none\nJOHARNESS_CHURN_LIMIT=6\n' >"${cwork}/joharness.conf"
out="$(ci_churn)"
expect "the conf sets the ceiling, as the environment does" \
  "hot file.txt rewritten in 6 commits on this branch (ceiling 6)" "$out"
if ci_rc; then
  fail "a ceiling set in the conf fails ci"
else
  pass "a ceiling set in the conf fails ci"
fi
printf 'JOHARNESS_ENV=none\nJOHARNESS_CHURN_LIMIT=0\n' >"${cwork}/joharness.conf"
if ci_rc; then
  pass "and the conf can lift it, the same visible escape"
else
  fail "and the conf can lift it, the same visible escape"
fi
printf 'JOHARNESS_ENV=none\n' >"${cwork}/joharness.conf"

# The exit the research step reaches: a Churn-research trailer restarts the
# count for its file at its commit, once per conflicting pair. Same six-commit
# history, ceiling 6: red without a record (above), counted from it with one.
git -C "$cwork" checkout -qb researched hammering
churn_rec() { # <message> — one commit touching the hot file, message as given
  printf 'fix %s\n' "$RANDOM" >>"${cwork}/hot file.txt"
  git -C "$cwork" add -- "hot file.txt" && git -C "$cwork" commit -qm "$1"; }

churn_rec "$(printf 'not a record\n\nChurn-research: hot file.txt: order alone')"
churn_rec "$(printf 'wrong file\n\nChurn-research: other.txt: order vs speed')"
out="$(JOHARNESS_CHURN_LIMIT=6 ci_churn)"
expect "a record with no pair, or for another file, restarts nothing" \
  "hot file.txt rewritten in 8 commits on this branch (ceiling 6)" "$out"

churn_rec "$(printf 'fix once\n\nChurn-research: hot file.txt: round order vs review speed')"
out="$(JOHARNESS_CHURN_LIMIT=6 ci_churn)"
expect "a research record restarts the count at its commit" \
  "quiet (max 1 commits per file)" "$out"
expect "ci names the record it counts from" \
  "counted from research record $(git -C "$cwork" rev-parse --short=12 HEAD)" "$out"
out="$(CLAUDE_PROJECT_DIR="$cwork" JOHARNESS_CONF="${cwork}/joharness.conf" \
  GITHUB_ACTIONS='' JOHARNESS_CHURN_LIMIT=6 "${cwork}/joharness.sh" ci 2>&1)"
expect "a green ci still prints the record for the reviewer" \
  "counted from research record" "$out"
if JOHARNESS_CHURN_LIMIT=6 ci_rc; then
  pass "the recorded research step turns the churn gate green"
else
  fail "the recorded research step turns the churn gate green"
fi

for i in 2 3 4 5 6; do
  churn_rec "patch again $i"
done
out="$(JOHARNESS_CHURN_LIMIT=6 ci_churn)"
expect "commits after the record past the ceiling are red again" \
  "hot file.txt rewritten in 6 commits on this branch (ceiling 6)" "$out"
if JOHARNESS_CHURN_LIMIT=6 ci_rc; then
  fail "churn after the record fails ci"
else
  pass "churn after the record fails ci"
fi

churn_rec "$(printf 'again\n\nChurn-research: hot file.txt: review speed vs round order')"
out="$(JOHARNESS_CHURN_LIMIT=6 ci_churn)"
expect "a second record for the same pair, either order, is churn again" \
  "hot file.txt rewritten in 7 commits on this branch (ceiling 6)" "$out"

churn_rec "$(printf 'case\n\nChurn-research: hot file.txt: Review  Speed vs round ORDER')"
out="$(JOHARNESS_CHURN_LIMIT=6 ci_churn)"
expect "the same pair in other case or spacing is churn again" \
  "hot file.txt rewritten in 8 commits on this branch (ceiling 6)" "$out"

git -C "$cwork" commit -q --allow-empty -m "$(printf 'empty\n\nChurn-research: hot file.txt: cache key vs path case')"
out="$(JOHARNESS_CHURN_LIMIT=6 ci_churn)"
expect "a record on a commit not touching its path restarts nothing" \
  "hot file.txt rewritten in 8 commits on this branch (ceiling 6)" "$out"
expect "and prints only the one record that restarted it" "records: 1" \
  "records: $(printf '%s\n' "$out" | grep -c 'counted from research record')"

churn_rec "$(printf 'new pair\n\nChurn-research: hot file.txt: cache key vs path case')"
out="$(JOHARNESS_CHURN_LIMIT=6 ci_churn)"
expect "a record naming a new pair restarts the count" \
  "quiet (max 1 commits per file)" "$out"

# A record for a file that is not the top one still prints: the reviewer reads
# every pair, not only the hottest file's.
for i in 1 2 3; do
  printf 'cold %s\n' "$i" >>"${cwork}/cold.txt"
  git -C "$cwork" add -- cold.txt && git -C "$cwork" commit -qm "cold $i"
done
out="$(ci_churn)"
expect "every record prints, not only the top file's" \
  "for hot file.txt (Churn-research trailer)" "$out"

# The path is the one ci prints: unquoted non-ASCII, and a path holding ": ".
churn_path() { # <path> <record message>: six commits, the last with the record
  local i
  for i in 1 2 3 4 5 6; do
    printf 'n %s\n' "$i" >>"${cwork}/$1"
    git -C "$cwork" add -- "$1"
    if [ "$i" = 6 ]; then git -C "$cwork" commit -qm "$2"
    else git -C "$cwork" commit -qm "edit $i"; fi
  done; }
git -C "$cwork" checkout -qb accents main
churn_path "café.py" "$(printf 'fix\n\nChurn-research: café.py: x vs y')"
out="$(JOHARNESS_CHURN_LIMIT=6 ci_churn)"
expect "a non-ASCII path is recorded as written" \
  "for café.py (Churn-research trailer)" "$out"
refute "and its count restarted" "rewritten in 6 commits" "$out"
if ( : >"${cwork}/a: b.txt" ) 2>/dev/null; then
  git -C "$cwork" checkout -qb colons main
  churn_path "a: b.txt" "$(printf 'fix\n\nChurn-research: a: b.txt: x vs y')"
  out="$(JOHARNESS_CHURN_LIMIT=6 ci_churn)"
  expect "a path holding ': ' is recorded whole" \
    "for a: b.txt (Churn-research trailer)" "$out"
  refute "and its count restarted" "rewritten in 6 commits" "$out"
  git -C "$cwork" checkout -qb versus main
  churn_path "a vs b.md" "$(printf 'fix\n\nChurn-research: a vs b.md: x vs y')"
  out="$(JOHARNESS_CHURN_LIMIT=6 ci_churn)"
  expect "a path holding ' vs ' is recorded whole" \
    "for a vs b.md (Churn-research trailer)" "$out"
else
  skip "a path holding ': ' is recorded whole" "the filesystem refuses ':' in a name"
fi

git -C "$cwork" checkout -qb calm main
printf 'one\n' >"${cwork}/calm.txt"
commit_all "$cwork" "single change"
out="$(ci_churn)"
expect "a calm branch reports quiet" "quiet (max 1 commits per file)" "$out"

# A name holding a bidi byte prints as `?` on all three lines (issue #1056).
_cb=$'\342\200\256'
ci_churn_v() { CLAUDE_PROJECT_DIR="$cwork" JOHARNESS_CONF="${cwork}/joharness.conf" \
  GITHUB_ACTIONS='' "${cwork}/joharness.sh" ci -v 2>&1 | sed -n '/== churn/,/^$/p'; }
git -C "$cwork" checkout -qb bidiname main
for i in 1 2 3 4 5 6; do
  printf '%s\n' "$i" >>"${cwork}/bi${_cb}di.txt"
  commit_all "$cwork" "bidi $i"
done
out="$(ci_churn_v)"
expect "touched in: a bidi name shows '?'" "bi?di.txt touched in 6 commits" "$out"
refute "touched in: no bidi bytes" "$_cb" "$out"
out="$(JOHARNESS_CHURN_LIMIT=6 ci_churn_v)"
expect "rewritten in: a bidi name shows '?'" "bi?di.txt rewritten in 6 commits" "$out"
refute "rewritten in: no bidi bytes" "$_cb" "$out"
printf 'fix\n' >>"${cwork}/bi${_cb}di.txt"
commit_all "$cwork" "$(printf 'fix\n\nChurn-research: bi%sdi.txt: x vs y' "$_cb")"
out="$(ci_churn_v)"
expect "research record: a bidi name shows '?'" "for bi?di.txt (Churn-research trailer)" "$out"
refute "research record: no bidi bytes" "$_cb" "$out"
git -C "$cwork" checkout -q main
