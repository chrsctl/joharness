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

# ts_case <label> <cmd...>: pass when the command succeeds.
ts_case() {
  local label="$1"; shift
  if "$@"; then pass "$label"; else fail "$label"; fi
}
ts_differs() { [ -n "$1" ] && [ "$1" != "$2" ]; }
ts_same() { [ -n "$1" ] && [ "$1" = "$2" ]; }

t0="$(ts)"
if grep -Eq '^tree [0-9a-f]{40} head [0-9a-f]{40}$' <<<"$t0"; then
  pass "tree-state prints one tree/head line"
else
  fail "tree-state prints one tree/head line"; indent "$t0"; printf '\n'
fi
ts_case "the same tree twice prints the same line" ts_same "$(ts_tree "$t0")" "$(ts_tree "$(ts)")"

printf 'two\n' >"${tswork}/a.txt"
t1="$(ts)"
ts_case "a tracked edit changes tree" ts_differs "$(ts_tree "$t1")" "$(ts_tree "$t0")"
ts_case "and leaves head" ts_same "$(ts_head "$t1")" "$(ts_head "$t0")"

printf 'new\n' >"${tswork}/untracked.txt"
t2="$(ts)"
ts_case "an untracked file changes tree" ts_differs "$(ts_tree "$t2")" "$(ts_tree "$t1")"

printf 'noise\n' >"${tswork}/ignored.log"
ts_case "an ignored file leaves the line alone" ts_same "$(ts_tree "$t2")" "$(ts_tree "$(ts)")"

printf 'staged\n' >"${tswork}/s.txt"
git -C "$tswork" add s.txt
st_before="$(git -C "$tswork" diff --cached --name-status)"
t_s="$(ts)"
st_after="$(git -C "$tswork" diff --cached --name-status)"
[ -n "$st_before" ] || fail "a change was staged for the index case"
ts_case "the real index is untouched (staged set identical)" \
  ts_same "$(ts_tree "$t_s")$st_before" "$(ts_tree "$t_s")$st_after"

t3="$(ts)"
commit_all "$tswork" "advance"
t4="$(ts)"
ts_case "a commit changes head" ts_differs "$(ts_head "$t4")" "$(ts_head "$t3")"

ts_case "manager.md names tree-state" grep -q 'tree-state' "${ROOT}/.claude/commands/manager.md"
