# joharness.sh ci: retire outcome — one selftest topic, sourced by ../selftest.sh
# in the order that file lists.
#
# Not runnable alone and not meant to be: the runner defines the assertion
# helpers, the counters and the shared fixtures, and sourcing is inlining.
#
# A commit that deletes a plan file carries one `Outcome: shipped|no-op`
# trailer (or a later EMPTY commit on the branch's own line does), and the branch's diff agrees (.agents/docs/plans.md, Lifecycle).
# shellcheck shell=bash

step "joharness.sh ci: retire outcome"

rorigin="${TMP}/rooorigin.git"
git init -q --bare "$rorigin"
rwork="${TMP}/roowork"
mkdir -p "${rwork}/.agents/harness" "${rwork}/.agents/env/none" \
  "${rwork}/docs/handover" "${rwork}/docs/plans"
cp "${ROOT}/joharness.sh" "${rwork}/joharness.sh"
printf '#!/usr/bin/env bash\nprintf "1 passed, 0 failed\\n"\nexit 0\n' >"${rwork}/.agents/harness/selftest.sh"
chmod +x "${rwork}/.agents/harness/selftest.sh" "${rwork}/joharness.sh"
for _s in p1 p2 p3 p4 p5 p7 p8 p9 p10 p11 p12 p13 p14 p15 p16 p17 p18 p19 p20 p21 p22 p23 p24 p25 p26 p27 p28 p29 p30 p31 p32 p33 p34 p35 p36 p37 p38 p39 p40 p41; do
  printf -- '---\nplan: %s\nurgency: normal\nagent: sonnet\neffort: high\n---\n\n## Assumptions\n\nNone.\n' \
    "$_s" >"${rwork}/docs/plans/${_s}.md"
done
# Names git quotes (cases 42 and 44), one a shell quote ends (45), and one
# holding a bidi control and a C1 control (47, byte escapes on purpose).
_bidi=$'b\342\200\256c\302\233-café'
for _s in café $'a\eb' "q'r" "$_bidi"; do
  printf -- '---\nplan: x\n---\n' >"${rwork}/docs/plans/${_s}.md"
done
printf 'line one\nline two\n' >"${rwork}/docs/plans/RETIRED.md"
git init -q "$rwork"
git -C "$rwork" symbolic-ref HEAD refs/heads/main
commit_all "$rwork" "scratch harness"
git -C "$rwork" remote add origin "$rorigin"
git -C "$rwork" push -qu origin main

rj() { CLAUDE_PROJECT_DIR="$rwork" JOHARNESS_CONF="${rwork}/joharness.conf" \
  GITHUB_ACTIONS='' GITHUB_BASE_REF="${ROO_BASE_REF:-}" \
  "${rwork}/joharness.sh" "$@" 2>&1; }
roo_section() { sed -n '/== retire outcome/,/^$/p' <<<"$1"; }

# <branch> <plan stem> <trailer lines, may be empty> <code path, may be empty>
roo_case() {
  git -C "$rwork" checkout -q main
  git -C "$rwork" checkout -qb "$1"
  git -C "$rwork" rm -q "docs/plans/${2}.md"
  [ -z "$4" ] || { mkdir -p "$(dirname "${rwork}/$4")"; printf 'x\n' >"${rwork}/$4"; }
  git -C "$rwork" add -A
  if [ -n "$3" ]; then
    git -C "$rwork" commit -qm "retire $2" -m "$3"
  else
    git -C "$rwork" commit -qm "retire $2"
  fi
  roo_section "$(rj ci -v)"
}

out="$(roo_case c1 p1 '' src.txt)"
expect "1: a plan delete with no trailer is red" "with no Outcome: trailer" "$out"
out="$(roo_case c2 p2 'Outcome: shipped' src.txt)"
refute "2: shipped with a code path is green" "Outcome" "$out"
out="$(roo_case c3 p3 'Outcome: shipped' docs/research/n.md)"
expect "3: shipped with only queue paths is red" "shipped but the branch changes only queue files" "$out"
out="$(roo_case c4 p4 'Outcome: no-op' docs/handover/w.md)"
refute "4: no-op with only queue paths is green" "Outcome" "$out"
out="$(roo_case c5 p5 'Outcome: no-op' src.txt)"
expect "5: no-op with a code path is red" "no-op but the branch changes src.txt" "$out"

# 6: a ledger line removed, the file kept: no plan deleted, nothing judged.
git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb c6
printf 'line one\n' >"${rwork}/docs/plans/RETIRED.md"
commit_all "$rwork" "trim the ledger"
out="$(roo_section "$(rj ci -v)")"
refute "6: a kept RETIRED.md is not judged" "Outcome" "$out"

out="$(roo_case c7 p7 $'Outcome: shipped\nOutcome: no-op' src.txt)"
expect "7: two trailers is red" "2 Outcome: trailers" "$out"
out="$(roo_case c8 p8 'Outcome: Shipped' src.txt)"
expect "8: Outcome: Shipped is red" "Outcome: 'Shipped' is not shipped|no-op" "$out"

# 9: Outcome: in its own paragraph above the attribution lines is not a trailer.
git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb c9
git -C "$rwork" rm -q docs/plans/p9.md
printf 'x\n' >"${rwork}/src.txt"
git -C "$rwork" add -A
git -C "$rwork" commit -qm "retire p9" -m "Outcome: shipped" -m $'Co-Authored-By: A <a@example.com>\nClaude-Session: s'
out="$(roo_section "$(rj ci -v)")"
expect "9: Outcome: outside the final trailer paragraph is named" "not in the final trailer paragraph" "$out"
refute "9: a stray on the delete itself names no second commit" "deleted in" "$out"

# 10: a lowercase stray-paragraph line is named too (git matches trailer keys
# case-insensitively, so the diagnosis must too).
git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb c10
git -C "$rwork" rm -q docs/plans/p10.md
printf 'x\n' >"${rwork}/src.txt"
git -C "$rwork" add -A
git -C "$rwork" commit -qm "retire p10" -m "outcome: shipped" -m $'Co-Authored-By: A <a@example.com>\nClaude-Session: s'
out="$(roo_section "$(rj ci -v)")"
expect "10: a lowercase stray outcome: line is named" "not in the final trailer paragraph" "$out"

# 11: an empty Outcome: IN the final paragraph is a trailer, not a stray line.
git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb c11
git -C "$rwork" rm -q docs/plans/p11.md
printf 'x\n' >"${rwork}/src.txt"
git -C "$rwork" add -A
git -C "$rwork" commit -qm "retire p11" -m $'Outcome:\nCo-Authored-By: A <a@example.com>'
out="$(roo_section "$(rj ci -v)")"
refute "11: an empty Outcome: trailer is not called stray" "not in the final trailer paragraph" "$out"
expect "11: an empty Outcome: trailer reads as no trailer" "no Outcome: trailer" "$out"

# 12: a pushed delete with no trailer is repaired by a later empty commit
# carrying it: no history rewrite, no new branch (chrsctl/gx, 2026-12-07).
out="$(roo_case c12 p12 '' src.txt)"
expect "12: before the repair, the hint is the whole repair command" \
  "git commit --allow-empty -m 'Outcome of p12' -m 'Outcome: shipped'" "$out"
expect "12: and where the attribution goes" \
  "your Co-Authored-By lines go in that last -m, each on a line of its own" "$out"
git -C "$rwork" commit -q --allow-empty -m "Outcome of p12" -m "Outcome: shipped"
out="$(roo_section "$(rj ci -v)")"
refute "12: a later empty commit's trailer repairs the delete" "Outcome" "$out"

# 13: the stand-in is judged like the delete's own trailer.
out="$(roo_case c13 p13 '' src.txt)"
git -C "$rwork" commit -q --allow-empty -m "Outcome of p13" -m "Outcome: no-op"
out="$(roo_section "$(rj ci -v)")"
expect "13: a stand-in no-op with a code path is red" "no-op but the branch changes src.txt" "$out"
expect "13: the stand-in commit is named" "trailer on" "$out"

# 14: a later commit that deletes a plan itself stands in for no earlier one.
out="$(roo_case c14 p14 '' src.txt)"
git -C "$rwork" rm -q docs/plans/p15.md
git -C "$rwork" commit -qm "retire p15" -m "Outcome: shipped"
out="$(roo_section "$(rj ci -v)")"
expect "14: a later plan delete's trailer is its own, not a stand-in" "deletes docs/plans/p14.md with no Outcome: trailer" "$out"

# 15: a base commit a merge of the base brought stands in for nothing (it is
# older than the delete): the branch's own delete still has no outcome.
out="$(roo_case c15 p16 '' src.txt)"
git -C "$rwork" checkout -q main
git -C "$rwork" commit -q --allow-empty -m "Outcome of another" -m "Outcome: shipped"
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -q c15
git -C "$rwork" merge -q --no-edit main
out="$(roo_section "$(rj ci -v)")"
expect "15: a merged base commit's trailer is no stand-in" "deletes docs/plans/p16.md with no Outcome: trailer" "$out"

# 16: a repair whose Outcome: sits above the attribution paragraph is named,
# not met with the same no-trailer line again.
out="$(roo_case c16 p17 '' src.txt)"
git -C "$rwork" commit -q --allow-empty -m "Outcome of p17" -m "Outcome: shipped" -m 'Co-Authored-By: A <a@example.com>'
out="$(roo_section "$(rj ci -v)")"
expect "16: a stray repair line is named, with the delete it is for" "(put it with Co-Authored-By); for docs/plans/p17.md, deleted in" "$out"

# 17: the hint's command, run as printed, repairs the delete.
out="$(roo_case c17 p18 '' src.txt)"
_fix="$(printf '%s\n' "$out" | sed -n 's/^ *\(git commit --allow-empty .*\)$/\1/p' | head -n 1)"
expect "17: the hint prints a command" "git commit --allow-empty" "$_fix"
(cd "$rwork" && eval "$_fix" >/dev/null)
out="$(roo_section "$(rj ci -v)")"
refute "17: run as printed, it repairs the delete" "Outcome" "$out"

# 18: a pushed delete with a WRONG value is repaired the same way: the
# newest trailer wins over the delete's own.
out="$(roo_case c18 p19 'Outcome: shipped' docs/handover/w18.md)"
expect "18: before, shipped on a queue-only branch is red" "shipped but the branch changes only queue files" "$out"
expect "18: and the hint prints the value the diff needs" "-m 'Outcome: no-op'" "$out"
git -C "$rwork" commit -q --allow-empty -m "Outcome of p19" -m "Outcome: no-op"
out="$(roo_section "$(rj ci -v)")"
refute "18: a later no-op repairs a wrong shipped" "Outcome" "$out"

# 19: a later WORK commit's trailer or prose stands in for nothing: only an
# empty commit is a repair.
out="$(roo_case c19 p20 '' src.txt)"
printf 'y\n' >"${rwork}/other.txt"
git -C "$rwork" add -A
git -C "$rwork" commit -qm "more work" -m "Outcome: shipped"
out="$(roo_section "$(rj ci -v)")"
expect "19: a work commit's trailer is no stand-in" "deletes docs/plans/p20.md with no Outcome: trailer" "$out"

# 20: a wrong value on the delete and a misplaced repair: the repair's
# stray line is named, not the same red and hint again.
out="$(roo_case c20 p21 'Outcome: no-op' src.txt)"
git -C "$rwork" commit -q --allow-empty -m "Outcome of p21" -m "Outcome: shipped" -m 'Co-Authored-By: A <a@example.com>'
out="$(roo_section "$(rj ci -v)")"
expect "20: the misplaced repair, the newest attempt, is named over the wrong value" \
  "(put it with Co-Authored-By); for docs/plans/p21.md, deleted in" "$out"

# 21: a repair commit on a side branch cut AFTER the delete and merged back
# is not on the branch's own line (only --first-parent keeps it out).
out="$(roo_case c21 p22 '' src.txt)"
git -C "$rwork" checkout -qb side21
git -C "$rwork" commit -q --allow-empty -m "Outcome of p22" -m "Outcome: shipped"
git -C "$rwork" checkout -q c21
git -C "$rwork" merge -q --no-ff --no-edit side21
out="$(roo_section "$(rj ci -v)")"
expect "21: a merged side branch's repair is no stand-in" "deletes docs/plans/p22.md with no Outcome: trailer" "$out"

# 22: the newest repair attempt decides: a misplaced one after an older,
# wrong repair is named, never passed over for the older one.
out="$(roo_case c22 p23 '' src.txt)"
git -C "$rwork" commit -q --allow-empty -m "Outcome of p23" -m "Outcome: no-op"
git -C "$rwork" commit -q --allow-empty -m "Outcome of p23" -m "Outcome: shipped" -m 'Co-Authored-By: A <a@example.com>'
out="$(roo_section "$(rj ci -v)")"
expect "22: the newest, misplaced attempt is named" "not in the final trailer paragraph" "$out"

# 23: a repair whose Outcome: is the subject (git reads no trailer there) is
# named as misplaced, not met with the same no-trailer line again.
out="$(roo_case c23 p24 '' src.txt)"
git -C "$rwork" commit -q --allow-empty -m "Outcome: shipped"
out="$(roo_section "$(rj ci -v)")"
expect "23: a subject-line repair is named" "not in the final trailer paragraph" "$out"

# 24: an empty-valued repair is the newest attempt: it is reported, not
# passed over for the delete's own wrong value.
out="$(roo_case c24 p25 'Outcome: no-op' src.txt)"
git -C "$rwork" commit -q --allow-empty -m "Outcome of p25" -m $'Outcome:\nCo-Authored-By: A <a@example.com>'
out="$(roo_section "$(rj ci -v)")"
expect "24: an empty-valued repair is named" "(trailer on" "$out"
refute "24: not the delete's no-op again" "no-op but the branch changes" "$out"

# 25 to 28: a `pull_request` run checks out refs/pull/N/merge, detached, the
# base as first parent: the branch's line is the second parent's (issue #975).
# <branch> [base branch]: check a detached --no-ff merge of it into the base,
# then leave it.
roo_merge_ref() {
  git -C "$rwork" checkout -q --detach "${2:-main}"
  git -C "$rwork" merge -q --no-ff --no-edit "$1"
  roo_section "$(rj ci -v)"
  git -C "$rwork" checkout -q "$1"
}
out="$(roo_case c25 p26 '' src.txt)"
git -C "$rwork" commit -q --allow-empty -m "Outcome of p26" -m "Outcome: shipped"
out="$(roo_merge_ref c25)"
refute "25: on the merge ref, the branch's repair stands in" "Outcome" "$out"

out="$(roo_case c26 p27 '' src.txt)"
out="$(roo_merge_ref c26)"
expect "26: on the merge ref, no repair is still red" "deletes docs/plans/p27.md with no Outcome: trailer" "$out"

# 27: the same parent shape ON a branch is no merge ref: a branch with no
# commit of its own that merged a side branch takes nothing from it.
git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb side27
git -C "$rwork" rm -q docs/plans/p28.md
printf 'x\n' >"${rwork}/src.txt"
git -C "$rwork" add -A
git -C "$rwork" commit -qm "retire p28"
git -C "$rwork" commit -q --allow-empty -m "Outcome of p28" -m "Outcome: shipped"
git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb c27
git -C "$rwork" merge -q --no-ff --no-edit side27
out="$(roo_section "$(rj ci -v)")"
expect "27: on a branch, a merged side branch's repair is no stand-in" "deletes docs/plans/p28.md with no Outcome: trailer" "$out"

# 28: detached on a branch's merge of an unmerged side branch is no merge ref:
# HEAD^1 is not on the base (only that guard keeps it out), so the walk stays
# on the first parent and finds the repair.
out="$(roo_case c28 p29 '' src.txt)"
git -C "$rwork" commit -q --allow-empty -m "Outcome of p29" -m "Outcome: shipped"
git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb side28
git -C "$rwork" commit -q --allow-empty -m "side work"
git -C "$rwork" checkout -q c28
git -C "$rwork" merge -q --no-ff --no-edit side28
git -C "$rwork" checkout -q --detach
out="$(roo_section "$(rj ci -v)")"
git -C "$rwork" checkout -q c28
refute "28: detached on a branch's own merge, its repair still stands in" "Outcome" "$out"

# 29 to 31: a stacked pull request's merge ref has its own base as first
# parent, and GITHUB_BASE_REF names that base (issue #983).
# <base branch>: cut it off main with one commit, push it.
roo_stack_base() {
  git -C "$rwork" checkout -q main
  git -C "$rwork" checkout -qb "$1"
  git -C "$rwork" commit -q --allow-empty -m "base work on $1"
  git -C "$rwork" push -q origin "$1"
}
# <branch> <base branch> <plan stem>: delete the plan with no trailer.
roo_stacked() {
  git -C "$rwork" checkout -qb "$1" "$2"
  git -C "$rwork" rm -q "docs/plans/${3}.md"
  printf 'x\n' >"${rwork}/src.txt"
  git -C "$rwork" add -A
  git -C "$rwork" commit -qm "retire $3"
}
roo_stack_base sb29
roo_stacked c29 sb29 p30
git -C "$rwork" commit -q --allow-empty -m "Outcome of p30" -m "Outcome: shipped"
out="$(ROO_BASE_REF=sb29 roo_merge_ref c29 sb29)"
refute "29: on a stacked merge ref, the branch's repair stands in" "Outcome" "$out"

roo_stack_base sb30
roo_stacked c30 sb30 p31
out="$(ROO_BASE_REF=sb30 roo_merge_ref c30 sb30)"
expect "30: on a stacked merge ref, no repair is still red" "deletes docs/plans/p31.md with no Outcome: trailer" "$out"

# 31: the base gains, after the stack is cut, a delete and its repair: they
# are the base's, so the merge base must be the stacked base too.
roo_stack_base sb31
git -C "$rwork" checkout -qb c31
printf 'x\n' >"${rwork}/src.txt"
commit_all "$rwork" "stacked work, no plan"
git -C "$rwork" checkout -q sb31
git -C "$rwork" rm -q docs/plans/p32.md
git -C "$rwork" commit -qm "retire p32"
git -C "$rwork" commit -q --allow-empty -m "Outcome of p32" -m "Outcome: shipped"
git -C "$rwork" push -q origin sb31
out="$(ROO_BASE_REF=sb31 roo_merge_ref c31 sb31)"
refute "31: the base's repaired delete is not the stacked branch's" "Outcome" "$out"

# 32 to 34: main holds commits and files the stacked base lacks: a repaired
# delete merged --no-ff (its repair is off any first parent the head walks) and
# a code file. They are main's, never the stacked head's.
roo_stack_base sb32
git -C "$rwork" checkout -qb c32 sb32
printf 'x\n' >"${rwork}/src.txt"
commit_all "$rwork" "stacked work, no plan"
git -C "$rwork" checkout -qb c34 sb32
git -C "$rwork" rm -q docs/plans/p34.md
git -C "$rwork" commit -qm "retire p34" -m "Outcome: no-op"
git -C "$rwork" checkout -qb side32 main
git -C "$rwork" rm -q docs/plans/p33.md
printf 'm\n' >"${rwork}/main-code.txt"
git -C "$rwork" add -A
git -C "$rwork" commit -qm "retire p33"
git -C "$rwork" commit -q --allow-empty -m "Outcome of p33" -m "Outcome: shipped"
git -C "$rwork" checkout -q main
git -C "$rwork" merge -q --no-ff --no-edit side32
git -C "$rwork" push -q origin main
for _b in c32 c34; do
  git -C "$rwork" checkout -q "$_b"
  git -C "$rwork" merge -q --no-ff --no-edit main
done
out="$(ROO_BASE_REF=sb32 roo_merge_ref c32 sb32)"
refute "32: main merged into a stacked branch brings no delete to answer for" "Outcome" "$out"
out="$(ROO_BASE_REF=sb32 roo_merge_ref main sb32)"
refute "33: a promotion of main answers for no delete of main's" "Outcome" "$out"
out="$(ROO_BASE_REF=sb32 roo_merge_ref c34 sb32)"
refute "34: main's code files do not turn a stacked no-op red" "Outcome" "$out"
# 35: main edits the merged file again, the head not merging it.
git -C "$rwork" checkout -q main
printf 'm2\n' >"${rwork}/main-code.txt"
commit_all "$rwork" "main moves on"
git -C "$rwork" push -q origin main
out="$(ROO_BASE_REF=sb32 roo_merge_ref c34 sb32)"
refute "35: main moving on changes nothing" "Outcome" "$out"
# 36: a cherry-pick of main is the branch's own work.
git -C "$rwork" checkout -qb c36 sb32
git -C "$rwork" cherry-pick "$(git -C "$rwork" log -1 --format=%H main -- main-code.txt)" >/dev/null 2>&1 ||
  { git -C "$rwork" add -A; git -C "$rwork" -c core.editor=true cherry-pick --continue >/dev/null; }
git -C "$rwork" rm -q docs/plans/p35.md
git -C "$rwork" commit -qm "retire p35" -m "Outcome: shipped"
out="$(ROO_BASE_REF=sb32 roo_merge_ref c36 sb32)"
refute "36: a cherry-picked file of main ships" "Outcome" "$out"
# 37: base and main both edit one file, merged cleanly: neither is the head's.
git -C "$rwork" checkout -q main
printf '1\n2\n3\n4\n5\n6\n7\n' >"${rwork}/both.txt"
commit_all "$rwork" "a file of two editors"
git -C "$rwork" push -q origin main
roo_stack_base sb37
sed -i.bak 's/^1$/base/' "${rwork}/both.txt" && rm "${rwork}/both.txt.bak"
commit_all "$rwork" "base edits the top"
git -C "$rwork" push -q origin sb37
git -C "$rwork" checkout -qb c37
git -C "$rwork" rm -q docs/plans/p36.md
git -C "$rwork" commit -qm "retire p36" -m "Outcome: no-op"
git -C "$rwork" checkout -q main
sed -i.bak 's/^7$/main/' "${rwork}/both.txt" && rm "${rwork}/both.txt.bak"
commit_all "$rwork" "main edits the bottom"
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -q c37
git -C "$rwork" merge -q --no-ff --no-edit main
out="$(ROO_BASE_REF=sb37 roo_merge_ref c37 sb37)"
refute "37: a clean merge of both sides' edits is not the head's" "Outcome" "$out"
git -C "$rwork" checkout -q main

# 38: the stack's lower branch lands on main after the head merged main: two
# merge bases, and main's files are still not the head's.
roo_stack_base sb38
git -C "$rwork" checkout -q main
printf 'w\n' >"${rwork}/main-38.txt"
commit_all "$rwork" "main gains a code file"
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -qb c38 sb38
git -C "$rwork" rm -q docs/plans/p37.md
git -C "$rwork" commit -qm "retire p37" -m "Outcome: no-op"
git -C "$rwork" merge -q --no-ff --no-edit main
git -C "$rwork" checkout -q main
git -C "$rwork" merge -q --no-ff --no-edit sb38
git -C "$rwork" push -q origin main
out="$(ROO_BASE_REF=sb38 roo_merge_ref c38 sb38)"
refute "38: the base landing on main charges the head with nothing" "Outcome" "$out"
git -C "$rwork" checkout -q main

# 39: a git with no `merge-tree --write-tree` charges main's files, and says so.
_shim="${TMP}/rooshim"
mkdir -p "$_shim"
# shellcheck disable=SC2016 # written into the shim, expanded there
printf '#!/usr/bin/env bash\nfor a in "$@"; do [ "$a" != merge-tree ] || exit 129; done\nexec "%s" "$@"\n' \
  "$(command -v git)" >"${_shim}/git"
chmod +x "${_shim}/git"
git -C "$rwork" checkout -q --detach sb32
git -C "$rwork" merge -q --no-ff --no-edit c32
out="$(PATH="${_shim}:${PATH}" ROO_BASE_REF=sb32 rj ci -v)"
expect "39: no automatic merge is said, not silent" "no automatic merge here" "$out"
expect "39: once in each of the two stages" "2" \
  "$(grep -c 'no automatic merge here' <<<"$out")"
git -C "$rwork" checkout -q main

# 40: a code file whose name git quotes is still the head's own.
roo_stack_base sb40
git -C "$rwork" checkout -qb c40
git -C "$rwork" rm -q docs/plans/p38.md
printf 'x\n' >"${rwork}/café.txt"
git -C "$rwork" add -A
git -C "$rwork" commit -qm "retire p38" -m "Outcome: shipped"
out="$(ROO_BASE_REF=sb40 roo_merge_ref c40 sb40)"
refute "40: a quoted name ships" "Outcome" "$out"
git -C "$rwork" checkout -q main

# 41: a stray line in a very large message is still named (issue #994): through
# a pipe into grep -q, pipefail read git's SIGPIPE as "no match". A file, not
# -m: an argument that long can exceed the limit.
git -C "$rwork" checkout -qb c41 main
git -C "$rwork" rm -q docs/plans/p39.md
printf 'x\n' >"${rwork}/src.txt"
git -C "$rwork" add -A
{
  printf 'retire p39\n\nOutcome: shipped\n\n'
  awk 'BEGIN { for (i = 0; i < 5000; i++) printf "%059d\n", i }'
} >"${TMP}/roo-big-message"
git -C "$rwork" commit -qF "${TMP}/roo-big-message"
out="$(roo_section "$(rj ci -v)")"
expect "41: a stray line ahead of 300 KB is named" "not in the final trailer paragraph" "$out"
git -C "$rwork" checkout -q main

# 42 to 44: a name git quotes is judged, and no branch name is printed raw
# (issue #1000).
out="$(roo_case c42 café '' src.txt)"
expect "42: a non-ASCII plan stem is judged" "with no Outcome: trailer" "$out"
out="$(roo_case c43 p40 'Outcome: no-op' $'a\eb.txt')"
expect "43: a code name prints without its escape byte" "the branch changes a?b.txt" "$out"
refute "43: no escape byte" $'\e' "$out"
out="$(roo_case c44 $'a\eb' '' src.txt)"
expect "44: a plan name prints without its escape byte" "deletes docs/plans/a?b.md with no Outcome: trailer" "$out"
expect "44: the hint's stem too" "-m 'Outcome of a?b'" "$out"
refute "44: no escape byte" $'\e' "$out"
# 45: the hint is a command a session runs: a quote in the stem never ends
# its quoting. 46: the trailer value is branch text too.
out="$(roo_case c45 "q'r" '' src.txt)"
expect "45: the hint's stem holds no quote" "-m 'Outcome of q?r'" "$out"
out="$(roo_case c46 p41 $'Outcome: a\eb' src.txt)"
expect "46: a trailer value prints without its escape byte" "Outcome: 'a?b' is not shipped|no-op" "$out"
refute "46: no escape byte" $'\e' "$out"
git -C "$rwork" checkout -q main
# 47: nor reorders the terminal (issue #1021): bidi and C1 controls, while
# the letters around them print.
out="$(roo_case c47 "$_bidi" '' src.txt)"
expect "47: a plan name prints its bidi and C1 controls as ?" \
  "deletes docs/plans/b?c?-café.md with no Outcome: trailer" "$out"
refute "47: no bidi override" $'\342\200\256' "$out"
refute "47: no C1 control" $'\302\233' "$out"
git -C "$rwork" checkout -q main
