# joharness.sh tree-state — one selftest topic, sourced by ../selftest.sh in
# the order that file lists.
#
# Not runnable alone: the runner defines the helpers, counters and fixtures.
# shellcheck shell=bash

# --- entrypoint: tree-state -------------------------------------------------
# The fingerprint a verifier pass is fenced with: HEAD plus tracked changes
# plus untracked files, computed without touching the real index.
step "joharness.sh tree-state"

tswork="${TMP}/tswork"
mkdir -p "$tswork"
cp "${ROOT}/joharness.sh" "${tswork}/joharness.sh"
chmod +x "${tswork}/joharness.sh"
git init -q "$tswork"
git -C "$tswork" config user.email t@example.invalid
git -C "$tswork" config user.name t
printf 'ignored.log\n' >"${tswork}/.gitignore"
printf 'one\n' >"${tswork}/a.txt"
commit_all "$tswork" "scratch repo"

ts() { CLAUDE_PROJECT_DIR="$tswork" "${tswork}/joharness.sh" tree-state 2>&1; }
ts_tree() { sed -n 's/^tree \([0-9a-f]*\) head .*/\1/p' <<<"$1"; }
ts_head() { sed -n 's/^tree [0-9a-f]* head \([0-9a-f]*\)$/\1/p' <<<"$1"; }

t0="$(ts)"
if grep -Eq '^tree [0-9a-f]{40} head [0-9a-f]{40}$' <<<"$t0"; then
  pass "tree-state prints one tree/head line"
else
  fail "tree-state prints one tree/head line"; indent "$t0"; printf '\n'
fi
[ -n "$(ts_tree "$t0")" ] && [ "$(ts)" = "$t0" ] && pass "the same tree twice prints the same line" ||
  fail "the same tree twice prints the same line"

printf 'two\n' >"${tswork}/a.txt"
t1="$(ts)"
[ -n "$(ts_tree "$t1")" ] && [ "$(ts_tree "$t1")" != "$(ts_tree "$t0")" ] &&
  pass "a tracked edit changes tree" || fail "a tracked edit changes tree"
[ -n "$(ts_head "$t1")" ] && [ "$(ts_head "$t1")" = "$(ts_head "$t0")" ] &&
  pass "and leaves head" || fail "and leaves head"

printf 'new\n' >"${tswork}/untracked.txt"
t2="$(ts)"
[ -n "$(ts_tree "$t2")" ] && [ "$(ts_tree "$t2")" != "$(ts_tree "$t1")" ] &&
  pass "an untracked file changes tree" || fail "an untracked file changes tree"

printf 'noise\n' >"${tswork}/ignored.log"
[ -n "$(ts_tree "$t2")" ] && [ "$(ts)" = "$t2" ] && pass "an ignored file leaves the line alone" ||
  fail "an ignored file leaves the line alone"

printf 'staged\n' >"${tswork}/s.txt"
git -C "$tswork" add s.txt
st_before="$(git -C "$tswork" diff --cached --name-status)"
t_s="$(ts)"
st_after="$(git -C "$tswork" diff --cached --name-status)"
[ -n "$(ts_tree "$t_s")" ] && [ -n "$st_before" ] && [ "$st_before" = "$st_after" ] &&
  pass "the real index is untouched (staged set identical)" ||
  fail "the real index is untouched (staged set identical)"

t3="$(ts)"
commit_all "$tswork" "advance"
t4="$(ts)"
[ -n "$(ts_head "$t4")" ] && [ "$(ts_head "$t4")" != "$(ts_head "$t3")" ] &&
  pass "a commit changes head" || fail "a commit changes head"
