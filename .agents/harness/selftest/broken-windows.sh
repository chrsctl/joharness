# joharness.sh ci: broken windows — one selftest topic, sourced by ../selftest.sh in the
# order that file lists.
#
# Not runnable alone and not meant to be: the runner defines the
# assertion helpers, the counters and the shared fixtures, and sourcing
# is inlining — a topic that builds state a later topic reads behaves
# exactly as it did when they shared one file.
# shellcheck shell=bash

# A scratch repo, not this one (the stub selftest keeps the suite from
# re-entering itself). Every marker is built from parts: this file is a
# non-markdown file on the branch that adds it, and the lint reads it too.
step "joharness.sh ci: broken windows"

bworigin="${TMP}/bworigin.git"
git init -q --bare "$bworigin"
bwwork="${TMP}/bwwork"
mkdir -p "${bwwork}/.agents/harness" "${bwwork}/.agents/env/none" "${bwwork}/docs/handover"
cp "${ROOT}/joharness.sh" "${bwwork}/joharness.sh"
printf '#!/usr/bin/env bash\nprintf "1 passed, 0 failed\\n"\nexit 0\n' >"${bwwork}/.agents/harness/selftest.sh"
chmod +x "${bwwork}/.agents/harness/selftest.sh" "${bwwork}/joharness.sh"
bw_skip="it"".skip('later', () => {});"
bw_note="// TO""DO fix this"
# A marker the base already carries.
printf '%s\n' "$bw_skip" >"${bwwork}/old.js"
git init -q "$bwwork"
git -C "$bwwork" symbolic-ref HEAD refs/heads/main
commit_all "$bwwork" "scratch harness"
git -C "$bwwork" remote add origin "$bworigin"
git -C "$bwwork" push -qu origin main

# -v: a passing check prints its section too.
ci_bw() { CLAUDE_PROJECT_DIR="$bwwork" JOHARNESS_CONF="${bwwork}/joharness.conf" \
  GITHUB_ACTIONS='' GITHUB_BASE_REF="${BW_BASE_REF:-}" "${bwwork}/joharness.sh" ci -v 2>&1 |
  sed -n '/== broken windows/,/^$/p'; }

git -C "$bwwork" checkout -qb windows
printf 'line one\n%s\n' "$bw_skip" >"${bwwork}/spec.js"
commit_all "$bwwork" "add a skipped test"
out="$(ci_bw)"
expect "an added skip in a .js file is red, naming path and line" \
  "spec.js:2: it"".skip(" "$out"
expect "the red says how to waive" "window <path>" "$out"

# Same line in markdown, and the base's own marker: neither counts.
git -C "$bwwork" reset -q --hard origin/main
printf '%s\n' "$bw_skip" >"${bwwork}/notes.md"
printf 'more\n' >>"${bwwork}/old.js"
commit_all "$bwwork" "markdown and an untouched base marker"
out="$(ci_bw)"
refute "a markdown file is not a hit" "notes.md" "$out"
refute "a marker already on the base is not a hit" "old.js" "$out"
expect "that branch is clean" "clean" "$out"

# Whole words only: a longer identifier is not a note.
printf 'const TODOS = 1;\n%s\n' "$bw_note" >"${bwwork}/words.js"
commit_all "$bwwork" "words"
out="$(ci_bw)"
expect "a whole-word note is a hit" "words.js:2: TO""DO" "$out"
refute "a longer identifier is not" "words.js:1" "$out"

# Waivers, from this branch's own workstream file.
printf -- '---\nworkstream: bw\n---\n\n## Review\n\n- r1: window words.js kept on purpose (wontfix: tracked upstream)\n' \
  >"${bwwork}/docs/handover/bw.md"
commit_all "$bwwork" "waive the named path"
out="$(ci_bw)"
expect "a waiver for the named path passes it" "clean" "$out"

printf -- '---\nworkstream: bw\n---\n\n## Review\n\n- r1: window other.js kept on purpose (wontfix: tracked upstream)\n' \
  >"${bwwork}/docs/handover/bw.md"
commit_all "$bwwork" "waive a different path"
out="$(ci_bw)"
expect "a waiver for a different path does not" "words.js:2: TO""DO" "$out"

printf -- '---\nworkstream: bw\n---\n\n## Review\n\n- r1: window words.js no reason (fixed)\n' \
  >"${bwwork}/docs/handover/bw.md"
commit_all "$bwwork" "waiver without a wontfix reason"
out="$(ci_bw)"
expect "a bullet without a wontfix reason waives nothing" "words.js:2: TO""DO" "$out"

# The path is the word after the FIRST `window`, and later prose does not move it.
printf -- '---\nworkstream: bw\n---\n\n## Review\n\n- r1: window words.js kept, window of time (wontfix: tracked upstream)\n' \
  >"${bwwork}/docs/handover/bw.md"
commit_all "$bwwork" "waiver with window in the prose after it"
out="$(ci_bw)"
expect "a later window in the prose does not move the path" "clean" "$out"

# A waiver the head retired still waives on the merge ref `pull_request` checks
# out, where the walk from HEAD follows the base parent (issue #1028).
bw_waive='- r1: window late.js kept on purpose (wontfix: tracked upstream)'
bw_record() { # <file>
  mkdir -p "${bwwork}/docs/handover"
  printf -- '---\nworkstream: %s\n---\n\n## Review\n\n%s\n' "${1%.md}" "$bw_waive" \
    >"${bwwork}/docs/handover/$1"
}
git -C "$bwwork" checkout -q -f main
git -C "$bwwork" checkout -qb bwretired
printf '%s\n' "$bw_note" >"${bwwork}/late.js"
bw_record late.md
commit_all "$bwwork" "a waived note"
git -C "$bwwork" rm -q docs/handover/late.md
commit_all "$bwwork" "retire"
git -C "$bwwork" checkout -q --detach main
git -C "$bwwork" merge -q --no-ff --no-edit bwretired
out="$(ci_bw)"
expect "a retired waiver passes on the merge ref" "clean" "$out"

# Stacked: the base's live waiver for its own marker still counts.
git -C "$bwwork" checkout -q main
git -C "$bwwork" checkout -qb bwbase
printf '%s\n' "$bw_note" >"${bwwork}/late.js"
bw_record base.md
commit_all "$bwwork" "the base's marker and waiver"
git -C "$bwwork" push -q origin bwbase
git -C "$bwwork" checkout -qb bwtop
printf 'x\n' >"${bwwork}/top.txt"
commit_all "$bwwork" "stacked work"
git -C "$bwwork" checkout -q --detach bwbase
git -C "$bwwork" merge -q --no-ff --no-edit bwtop
out="$(BW_BASE_REF=bwbase ci_bw)"
expect "stacked merge ref: the base's live waiver still counts" "clean" "$out"
git -C "$bwwork" checkout -q main

# Stacked: the head's own retired waiver counts on the merge ref too.
git -C "$bwwork" checkout -qb bwplain main
git -C "$bwwork" commit -q --allow-empty -m "stacked base"
git -C "$bwwork" push -q origin bwplain
git -C "$bwwork" checkout -qb bwown
printf '%s\n' "$bw_note" >"${bwwork}/late.js"
bw_record own.md
commit_all "$bwwork" "a waived note"
git -C "$bwwork" rm -q docs/handover/own.md
commit_all "$bwwork" "retire"
git -C "$bwwork" checkout -q --detach bwplain
git -C "$bwwork" merge -q --no-ff --no-edit bwown
out="$(BW_BASE_REF=bwplain ci_bw)"
expect "stacked merge ref: the head's retired waiver passes" "clean" "$out"
git -C "$bwwork" checkout -q main

# Stacked, the head merged main: main's retired waiver is not the head's.
git -C "$bwwork" checkout -qb bwmain main
bw_record theirs.md
commit_all "$bwwork" "main's waiver"
git -C "$bwwork" rm -q docs/handover/theirs.md
commit_all "$bwwork" "main retires it"
git -C "$bwwork" checkout -q main
git -C "$bwwork" checkout -qb bwlow
git -C "$bwwork" commit -q --allow-empty -m "stacked base"
git -C "$bwwork" push -q origin bwlow
git -C "$bwwork" checkout -q main
git -C "$bwwork" merge -q --ff-only bwmain
git -C "$bwwork" push -q origin main
# Cut from the new main, so main's line is the first parent the lookup follows.
git -C "$bwwork" checkout -qb bwhigh main
git -C "$bwwork" merge -q --no-ff --no-edit bwlow
printf '%s\n' "$bw_note" >"${bwwork}/late.js"
commit_all "$bwwork" "an unwaived note"
git -C "$bwwork" checkout -q --detach bwlow
git -C "$bwwork" merge -q --no-ff --no-edit bwhigh
out="$(BW_BASE_REF=bwlow ci_bw)"
expect "stacked merge ref: main's retired waiver waives nothing" "late.js:1: TO""DO" "$out"
git -C "$bwwork" checkout -q main

# A name holding a bidi byte prints as `?` (issue #1056).
_bb=$'\342\200\256'
git -C "$bwwork" checkout -qb bwbidi main
printf '%s\n' "$bw_note" >"${bwwork}/bi${_bb}di.js"
commit_all "$bwwork" "a note in a bidi name"
out="$(ci_bw)"
expect "a hit on a bidi name shows '?'" "bi?di.js:1: TO""DO" "$out"
refute "and prints no bidi bytes" "$_bb" "$out"
git -C "$bwwork" checkout -q main
