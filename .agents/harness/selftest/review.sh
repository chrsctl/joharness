# joharness.sh review — one selftest topic, sourced by ../selftest.sh in the
# order that file lists.
#
# Not runnable alone and not meant to be: the runner defines the
# assertion helpers, the counters and the shared fixtures, and sourcing
# is inlining — a topic that builds state a later topic reads behaves
# exactly as it did when they shared one file.
# shellcheck shell=bash

# --- entrypoint: the review step -------------------------------------------
# Off by default and silent while off; on, ci reds a branch that reaches the
# edge with no review recorded, and only there. Same scratch-harness pattern as
# churn: the copy gets a selftest stub so the suite does not re-enter itself,
# and GITHUB_ACTIONS is cleared so a runner without shellcheck cannot own the
# exit code the review assertions read.
step "joharness.sh review"

rorigin="${TMP}/revieworigin.git"
git init -q --bare "$rorigin"
rwork="${TMP}/reviewwork"
mkdir -p "${rwork}/.agents/harness" "${rwork}/.agents/env/none" \
  "${rwork}/docs/handover" "${rwork}/docs/plans"
cp "${ROOT}/joharness.sh" "${rwork}/joharness.sh"
printf '#!/usr/bin/env bash\nprintf "1 passed, 0 failed\\n"\nexit 0\n' >"${rwork}/.agents/harness/selftest.sh"
chmod +x "${rwork}/.agents/harness/selftest.sh" "${rwork}/joharness.sh"
git init -q "$rwork"
git -C "$rwork" symbolic-ref HEAD refs/heads/main
commit_all "$rwork" "scratch harness"
git -C "$rwork" remote add origin "$rorigin"
git -C "$rwork" push -qu origin main

jr() { CLAUDE_PROJECT_DIR="$rwork" JOHARNESS_CONF="${rwork}/joharness.conf" \
  GITHUB_ACTIONS='' GITHUB_BASE_REF="${RV_BASE_REF:-}" \
  "${rwork}/joharness.sh" "$@" 2>&1; }
ci_review() { jr ci | sed -n '/== review/,/^$/p'; }
ci_rc_review() { CLAUDE_PROJECT_DIR="$rwork" JOHARNESS_CONF="${rwork}/joharness.conf" \
  GITHUB_ACTIONS='' GITHUB_BASE_REF="${RV_BASE_REF:-}" \
  "${rwork}/joharness.sh" ci >/dev/null 2>&1; }

# <file> <status> <pr> <extra-frontmatter> <review-bullets...>
write_ws() {
  local f="$1" status="$2" pr="$3" extra="$4"; shift 4
  # git removes a directory when its last tracked file goes, and this topic
  # `git rm`s the last workstream file twice and then checks out main. The
  # redirect below would fail silently into the gap and every case downstream
  # would assert against a file that does not exist. It kept happening because
  # every caller had to remember it; here it cannot be forgotten.
  # Count what still does it by hand:
  #   grep -c "mkdir -p .*docs/handover" .agents/harness/selftest/*.sh
  mkdir -p "${rwork}/docs/handover"
  { printf -- '---\nworkstream: %s\nstatus: %s\npr: %s\n' \
      "$(basename "$f" .md)" "$status" "$pr"
    [ -n "$extra" ] && printf '%s\n' "$extra"
    printf -- '---\n\n## Review\n\n'
    printf '%s\n' "$@"
  } >"${rwork}/docs/handover/${f}"
}

# On the base branch there is nothing past main to review.
out="$(JOHARNESS_REVIEW=on jr review)"
expect "base branch has nothing to review yet" "nothing to review yet" "$out"

# The verifier step prints where the depth prints. A rule naming a reader
# that never gets named at the moment it comes due is the exhortation this
# repo's own ledger says does not work.

git -C "$rwork" checkout -qb work
printf 'code\n' >"${rwork}/feature.txt"
write_ws ws.md in-progress none "agent: opus" ""
commit_all "$rwork" "work with an empty review section"

# Default: the step reports on demand, ci neither prints nor checks.
out="$(jr ci)"
refute "review gate silent by default" "== review" "$out"
out="$(jr review)"
expect "the verifier step prints beside the depth" \
  "verifier: spawn .claude/agents/verifier.md at opus" "$out"
# The rule, the printed step and agent-selection.md all name this path, and
# nothing asserted it exists: deleting it left `ci` green here while every
# consumer sync died on the missing DIRS entry (exit 3). Canonical-only —
# a consumer receives the file but does not own it. Decided ONCE, for this
# check and the content checks below, so the two cannot drift apart.
rv_canon=0
if [ -f "${ROOT}/joharness.conf" ] &&
   grep -q '^JOHARNESS_CANONICAL=1' "${ROOT}/joharness.conf" 2>/dev/null; then
  rv_canon=1
fi
if [ "$rv_canon" -ne 1 ]; then
  skip "the file the rule names exists" "consumer checkout"
elif [ -s "${ROOT}/.claude/agents/verifier.md" ]; then
  pass "the file the rule names exists"
else
  fail "the file the rule names exists"
fi
expect "and says what makes it worth spawning" "it did not" "$out"
expect "and says to declare a long run before the spawn" \
  "set next: running <N>m: verifier, ..., commit and" "$out"
expect "and to push it before the spawn" \
  "push (.agents/docs/manager-reference.md, Long run)" "$out"
expect "and the real next: after tree-state" \
  "on return, run tree-state, then push" "$out"
expect "and how its findings are marked" "returns (verifier)" "$out"
expect "standalone review runs with the gate off" "ci does not check" "$out"
expect "standalone review reads the tier's depth" "docs/handover/ws.md [opus" "$out"
expect "opus depth is the adversarial recipe" "does-it-reproduce" "$out"

# What the verifier cannot see (issue #267). It has Read, Grep, Glob and Bash
# and no control-plane call, and a research node whose evidence was live
# session records had to say its reviewer re-sampled nothing. The two files
# that must agree on WHICH claims that affects are read by different people —
# the reviewer reads one, the node author the other — so the boundary is one
# literal, on one marked line in verifier.md. The first check pins that line's
# token to the literal; the second looks the token up in the README, so a
# reword on either side alone reds. Needle first: an empty token fails rather
# than passing over anything. Canonical-only, decided above.
if [ "$rv_canon" -ne 1 ]; then
  skip "the verifier names what it cannot see" "consumer checkout"
else
  vf_doc="$(cat "${ROOT}/.claude/agents/verifier.md" 2>/dev/null)"
  rd_doc="$(cat "${ROOT}/.agents/docs/research.md" 2>/dev/null)"
  # shellcheck disable=SC2016  # literal backticks the marked line carries
  vf_tok="$(printf '%s\n' "$vf_doc" |
    sed -n 's/^The boundary, in the words the research doc also uses: `\(.*\)`\.$/\1/p' |
    head -1)"
  expect "the verifier names the boundary of its reach, on its marked line" \
    "outside this checkout" "$vf_tok"
  if [ -n "$vf_tok" ]; then
    expect "the research doc names the SAME boundary" "$vf_tok" "$rd_doc"
  else
    fail "the research doc names the SAME boundary (no marked boundary line in verifier.md)"
  fi
  expect "and still reports such a claim, marked, never skips it" \
    "Mark it UNVERIFIED, naming the reading you could not take." "$vf_doc"
  expect "and says what that mark is in a research node" \
    "best, never GROUNDED" "$vf_doc"
  expect "a node needing such a reading names its second context in Method" \
    "names its second context UP FRONT, in \`## Method\`, not at verification time." "$rd_doc"
  expect "and both honest answers" \
    "Two honest answers exist: the operator takes the reading, or a session" "$rd_doc"
fi

# Armed, but the work is mid-build: the review is not due until the edge, and
# a gate that reds from the claim commit on makes red a branch's normal state.
out="$(JOHARNESS_REVIEW=on ci_review)"
expect "below the edge the gate waits" "no record yet — gate fires at the edge" "$out"
if JOHARNESS_REVIEW=on ci_rc_review; then
  pass "mid-build ci stays green with the gate armed"
else
  fail "mid-build ci stays green with the gate armed"
fi

# At the edge by status, then by pull request: an empty section is not a pass.
write_ws ws.md review none "agent: opus" ""
commit_all "$rwork" "hand the work to the edge"
out="$(JOHARNESS_REVIEW=on ci_review)"
expect "status at the edge reds the missing record" \
  "NO findings recorded under ## Review, and this is the edge (status review)" "$out"
if JOHARNESS_REVIEW=on ci_rc_review; then
  fail "edge without a record fails ci"
else
  pass "edge without a record fails ci"
fi

write_ws ws.md in-progress 12 "agent: opus" ""
commit_all "$rwork" "open a pull request for it"
out="$(JOHARNESS_REVIEW=on ci_review)"
expect "an open pull request is the edge too" "this is the edge (pr 12)" "$out"
if JOHARNESS_REVIEW=on ci_rc_review; then
  fail "open pull request without a record fails ci"
else
  pass "open pull request without a record fails ci"
fi

# Only 'on' arms it, and a value that is neither names itself: a repo that
# believes it opted in must not get silence.
out="$(JOHARNESS_REVIEW=yes jr ci)"
refute "a value that is not 'on' leaves the gate off" "== review" "$out"
expect "an unreadable value names itself" "ignoring JOHARNESS_REVIEW='yes'" "$out"

# A record is counted, and counting it is no longer the whole gate: step 5
# spawns the independent reader at every depth, so a section holding only the
# author's own findings has not run the step. This case used to end here and
# pass; it is split in two because "a review happened" and "the reader read
# it" are different questions.
# Carries a verdict — this file is retired a few cases down, and an
# unmarked finding would trip the OTHER gate at that point
# (marker-gate-needs-no-done), which is not what this topic is testing.
write_ws ws.md review 12 "agent: opus" \
  "- r1: clean pass, adversarial, no findings. (no change needed)"
commit_all "$rwork" "record the review"
out="$(JOHARNESS_REVIEW=on ci_review)"
expect "a recorded finding is still counted" "1 finding(s) recorded" "$out"
expect "self-review alone does not satisfy the gate" \
  "none of them tagged (verifier), and this is the edge (pr 12)" "$out"
if JOHARNESS_REVIEW=on ci_rc_review; then
  fail "self-review-only findings red the edge"
else
  pass "self-review-only findings red the edge"
fi

# The same section with the reader's own finding in it. ONE tag is the bar.
write_ws ws.md review 12 "agent: opus" \
  "- r1: clean pass, adversarial, no findings. (verifier) (no change needed)"
commit_all "$rwork" "record what the reader returned"
out="$(JOHARNESS_REVIEW=on ci_review)"
expect "a recorded finding satisfies the gate" "1 finding(s) recorded" "$out"
refute "a tagged finding says nothing about the edge" \
  "none of them tagged (verifier)" "$out"
if JOHARNESS_REVIEW=on ci_rc_review; then
  pass "recorded review keeps ci green"
else
  fail "recorded review keeps ci green"
fi

# Mid-build the new check is as silent as the zero-findings case: the count,
# and not a word about a reader that is not due yet.
# TWO findings, so the count in the assertion below belongs to THIS file:
# ws.md above is also printing "1 finding(s) recorded", and a case that greps
# the whole block for that string passes with mid.md's section empty.
write_ws mid.md in-progress none "agent: opus" \
  "- r2: found it myself, still building. (fixed)" \
  "- r3: and a second one. (fixed)"
commit_all "$rwork" "an untagged finding mid-build"
out="$(JOHARNESS_REVIEW=on ci_review)"
expect "mid-build counts the finding" "2 finding(s) recorded" "$out"
refute "mid-build says nothing about the tag" "none of them tagged" "$out"
if JOHARNESS_REVIEW=on ci_rc_review; then
  pass "an untagged finding mid-build keeps ci green"
else
  fail "an untagged finding mid-build keeps ci green"
fi

# Not one tag per finding. A branch that found five things itself and one
# through the reader has run the step.
write_ws mid.md review none "agent: opus" \
  "- r2: mine. (fixed)" "- r3: mine too. (fixed)" \
  "- r4: (verifier) the one it caught. (fixed)" "- r9: (verifier) pass over aaaaaaaa..bbbbbbbb: 0 findings (no change)"
commit_all "$rwork" "five of mine, one of theirs"
out="$(JOHARNESS_REVIEW=on ci_review)"
expect "a mixed section counts every finding" "4 finding(s) recorded" "$out"
if JOHARNESS_REVIEW=on ci_rc_review; then
  pass "one tagged finding among untagged ones satisfies the gate"
else
  fail "one tagged finding among untagged ones satisfies the gate"
fi

# The tag carries a CATEGORY in practice — `(verifier, budget)`, the tag plus what
# class of thing it is — and an `index(buf, "(verifier)")` could not see one. The
# branch that found this had 23 findings written that way and `review` reported
# "none of them tagged", at the edge, with the independent reader having run. A
# gate that cannot see the thing it demands is one sessions route around.
write_ws mid.md review none "agent: opus" \
  "- r6: (verifier, budget) the tag with what kind of finding it is. (fixed)" "- r9: (verifier) pass over aaaaaaaa..bbbbbbbb: 0 findings (no change)"
commit_all "$rwork" "a categorised tag"
if JOHARNESS_REVIEW=on ci_rc_review; then
  pass "a (verifier, <category>) tag counts, which is how they are written"
else
  fail "a (verifier, <category>) tag counts, which is how they are written"
fi
# And the bound stays a bound: a word that merely STARTS with it is not the tag.
write_ws mid.md review none "agent: opus" \
  "- r7: (verifiers) plural, which is nobody. (fixed)"
commit_all "$rwork" "a word that only starts with the tag"
if JOHARNESS_REVIEW=on ci_rc_review; then
  fail "(verifiers) must not satisfy the gate"
else
  pass "(verifiers) does not satisfy the gate"
fi

# A bullet is folded before the tag is tested — the same `^  [^ ]` rule
# fb_findings uses — so a tag written on the second line of a long finding
# counts. Testing only the bullet's own first line would red this branch.
write_ws mid.md review none "agent: opus" \
  "- r5: a finding long enough that the verdict and the attribution wrap onto" \
  "  the next line, which is where the tag ends up. (verifier) (fixed)" "- r9: (verifier) pass over aaaaaaaa..bbbbbbbb: 0 findings (no change)"
commit_all "$rwork" "a tag on a continuation line"
if JOHARNESS_REVIEW=on ci_rc_review; then
  pass "a (verifier) tag on a wrapped line counts"
else
  fail "a (verifier) tag on a wrapped line counts"
fi
# The SECTION bound. A tag outside `## Review` is not a recorded finding, and
# this file's own Goal says `(verifier)` in prose — so without the `in_r`
# guard the gate passes itself.
# Written out rather than through write_ws: this is the one fixture that
# needs a section BEFORE `## Review`, which the helper does not build.
cat >"${rwork}/docs/handover/mid.md" <<'WSEOF'
---
workstream: mid
status: review
pr: none
agent: opus
---

## Goal

What the (verifier) tag is for.

## Review

- r6: mine only. (fixed)
WSEOF
commit_all "$rwork" "a tag outside the review section"
if JOHARNESS_REVIEW=on ci_rc_review; then
  fail "a (verifier) tag outside ## Review does not satisfy the gate"
else
  pass "a (verifier) tag outside ## Review does not satisfy the gate"
fi

# The FINDING bound. The rule is that one FINDING carries the tag, so a line
# that is not a finding must not clear it — including the gate's own failure
# text, which a session has in its terminal at exactly the moment it is
# tempted to paste it.
write_ws mid.md review none "agent: opus" "- r7: mine only. (fixed)" "" \
  "Round 2 (verifier) ran." "" \
  "none of them tagged (verifier), and this is the edge (status review)"
commit_all "$rwork" "prose and a pasted red under the review heading"
out="$(JOHARNESS_REVIEW=on ci_review)"
expect "prose and pasted output are not findings" \
  "1 finding(s) recorded" "$out"
if JOHARNESS_REVIEW=on ci_rc_review; then
  fail "pasting the gate's own red does not satisfy it"
else
  pass "pasting the gate's own red does not satisfy it"
fi

git -C "$rwork" rm -q "docs/handover/mid.md"
commit_all "$rwork" "drop the wrapped-tag workstream"

# A workstream file the branch INHERITED. Its findings predate the tag rule
# and are not this branch's to answer for: 44 of 70 versions on this repo's
# own main carry findings and no tag. Redding here is the carve-out fin_gate
# already spells out.
write_ws inheritedtag.md review 31 "agent: sonnet" \
  "- r1: recorded before the tag rule existed. (fixed)"
commit_all "$rwork" "a record from before the rule"
git -C "$rwork" checkout -q main
git -C "$rwork" merge -q --no-edit work
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -q work
printf 'more\n' >>"${rwork}/feature.txt"
commit_all "$rwork" "work on top of the inherited record"
out="$(JOHARNESS_REVIEW=on ci_review)"
expect "an inherited untagged record is named, not redded" \
  "inherited from origin/main, not this" "$out"
if JOHARNESS_REVIEW=on ci_rc_review; then
  pass "an inherited untagged record does not red the branch"
else
  fail "an inherited untagged record does not red the branch"
fi
git -C "$rwork" rm -q "docs/handover/inheritedtag.md"
commit_all "$rwork" "drop the inherited record"

# Two workstreams on one branch owe two records. Checking only the first would
# pass the branch on a review that never covered the other half of its diff.
write_ws second.md review none "agent: sonnet" ""
commit_all "$rwork" "a second workstream, unreviewed"
out="$(JOHARNESS_REVIEW=on ci_review)"
expect "every workstream file on the branch is checked" \
  "docs/handover/second.md [sonnet" "$out"
expect "the reviewed one still reads as recorded" "1 finding(s) recorded" "$out"
if JOHARNESS_REVIEW=on ci_rc_review; then
  fail "one unreviewed workstream reds the branch"
else
  pass "one unreviewed workstream reds the branch"
fi
git -C "$rwork" rm -q "docs/handover/second.md"
commit_all "$rwork" "drop the second workstream"

# The conf path too — it is how a repo actually opts in.
printf 'JOHARNESS_REVIEW=on\n' >>"${rwork}/joharness.conf"
out="$(jr env)"
expect "env status shows the review knob" "review      : on" "$out"
git -C "$rwork" rm -q "docs/handover/ws.md"
printf 'more\n' >>"${rwork}/feature.txt"
commit_all "$rwork" "drop the workstream file"
out="$(ci_review)"
expect "conf opt-in arms the gate" "no workstream file on this branch" "$out"
expect "the gate says what it did not check" "by protocol" "$out"
# No workstream file, no depth, so no verifier step either — the step is
# printed beside a depth, and there is none to print beside.
refute "no verifier step where there is no depth" "verifier: spawn" "$out"
if ci_rc_review; then
  pass "no workstream file is not a red"
else
  fail "no workstream file is not a red"
fi

# Conf opt-in proven; take it back out so the cases below choose for
# themselves rather than inheriting it.
sed -i.bak '/^JOHARNESS_REVIEW=/d' "${rwork}/joharness.conf" && \
  rm -f "${rwork}/joharness.conf.bak"
commit_all "$rwork" "conf: gate back off"

# --- Loop step 7's gate, enforced rather than merely available -------------
# `finish` was a correct gate nobody had to run, and step 7 kept not
# happening: one workstream file sat on a base branch through 22 merges,
# named correctly by the gate every time anyone ran it. These pin the two
# strengths and, above all, that they do not fight the review gate.
#
# The finding below carries a verdict on purpose, unlike its neighbours
# above: this topic is about fin_gate's own strengths, not finding
# verdicts, and an unmarked one would now trip the OTHER gate the moment
# the ritual below retires the file (marker-gate-needs-no-done) — a
# collision with this block's own point, not a case for it.
git -C "$rwork" checkout -qb fingate main
write_ws fin.md in-progress none "agent: sonnet" "- r1: clean pass. (fixed)"
printf 'code\n' >>"${rwork}/feature.txt"
commit_all "$rwork" "mid-build, workstream file present as it should be"
out="$(jr ci)"
refute "mid-build says nothing about finish" "== finish" "$out"

# At the edge the file is SUPPOSED to be there: the review gate reads the
# ## Review section out of it, and step 7 puts the deletion in the pull
# request's FINAL state. A red here would fight the documented workflow and
# red every pull request from open until its last commit.
write_ws fin.md review 77 "agent: sonnet" "- r1: clean pass. (fixed)"
commit_all "$rwork" "open a pull request for it"
out="$(jr ci)"
expect "the edge names the file this merge would add" \
  "ADDS     docs/handover/fin.md" "$out"
expect "the edge is a report, not a red" "Reported, not failed" "$out"
if ci_rc_review; then
  pass "the edge does not red a branch still doing its review"
else
  fail "the edge does not red a branch still doing its review"
fi

# 'done' is the session's own word that it has finished, and it is strictly
# after review — nothing wants this file any more.
# 'done' quoted: bare, shellcheck reads it as a loop terminator (SC1010).
write_ws fin.md "done" 77 "agent: sonnet" "- r1: clean pass. (fixed)"
commit_all "$rwork" "say done with the file still present"
out="$(jr ci)"
refute "done is no longer a mere report" "Reported, not failed" "$out"
if ci_rc_review; then
  fail "a branch that says done and keeps its own file fails ci"
else
  pass "a branch that says done and keeps its own file fails ci"
fi

# A name git would quote by default: the quoted form ends in '"', not '.md',
# and gr_docs dropped it — an unretired file read as retired (issue 1039).
git -C "$rwork" config core.quotePath true
write_ws café.md "done" 77 "agent: sonnet" "- r1: clean pass. (fixed)"
commit_all "$rwork" "a second unretired file, name not ASCII"
out="$(jr ci)"
expect "a non-ASCII file name is still named" \
  "ADDS     docs/handover/café.md" "$out"
git -C "$rwork" rm -q "docs/handover/café.md"
git -C "$rwork" config --unset core.quotePath
commit_all "$rwork" "drop the non-ASCII one"

# The ritual, which is what the gate is asking for.
git -C "$rwork" rm -q "docs/handover/fin.md"
commit_all "$rwork" "finish ritual: delete the workstream file"
out="$(jr ci)"
refute "the ritual silences the gate" "== finish" "$out"
if ci_rc_review; then
  pass "the ritual makes ci green"
else
  fail "the ritual makes ci green"
fi

# Another session's file, inherited from the base branch, is not this
# branch's to answer for. A gate that fails for somebody else's omission is
# one sessions learn to route around — which is how this defect survived.
git -C "$rwork" checkout -q main
# git tracks no empty directory, and the cases above left docs/handover
# with nothing in it — and then the fixture below is never written and both
# assertions pass vacuously. Caught by reverting the rule they cover and
# watching them stay green. write_ws now makes the directory itself, so this
# no longer needs saying at every call site; the comment stays because the
# hazard is why the helper does it.
write_ws inherited.md review none "agent: sonnet" "- r1: x."
commit_all "$rwork" "base branch accretes another session's file"
# PUSHED, because the gate compares against origin/<base>, not the local
# branch. Committing only locally leaves the file genuinely absent from the
# base the gate reads, so it reads as this branch's add and the case being
# tested never happens.
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -qb fininherit main
printf 'more\n' >>"${rwork}/feature.txt"
commit_all "$rwork" "a branch that merely inherited it"
out="$(jr ci)"
refute "an inherited file is not this branch's add" "ADDS" "$out"
if ci_rc_review; then
  pass "an inherited file does not red the branch"
else
  fail "an inherited file does not red the branch"
fi
git -C "$rwork" checkout -q main
git -C "$rwork" rm -q "docs/handover/inherited.md"
commit_all "$rwork" "clean the base branch again"
git -C "$rwork" push -q origin main

# Tier falls back to the claimed plan when the workstream file names none,
# and to sonnet when neither does.
git -C "$rwork" checkout -qb tierfall main
mkdir -p "${rwork}/docs/plans" "${rwork}/docs/handover"
printf -- '---\nplan: p\nagent: haiku\n---\n' >"${rwork}/docs/plans/p.md"
write_ws t.md in-progress none "plan: p" "- r1: x (fixed)"
printf 'code\n' >"${rwork}/tier.txt"
commit_all "$rwork" "workstream claiming a haiku plan"
out="$(jr review)"
expect "tier falls back to the claimed plan's" "docs/handover/t.md [haiku" "$out"
expect "haiku depth is the one-pass recipe" "one pass, never zero" "$out"

write_ws t.md in-progress none "plan: none" "- r1: x (fixed)"
commit_all "$rwork" "workstream naming no plan"
out="$(jr review)"
expect "tier defaults to sonnet" "docs/handover/t.md [sonnet" "$out"

# A planning pass (plan: names a requirement, no plan file of that stem at
# the merge base): its reviewers run at opus, not fable, and the line names
# the round cap. Read from t.md's own block: ws.md's lines say opus too.
tblock() { awk '/^  docs\/handover\//{f=($1=="docs/handover/t.md")} f'; }
mkdir -p "${rwork}/docs/product"
git -C "$rwork" checkout -q main
printf '# r\n\n## Satisfied when\n\n1. x\n' >"${rwork}/docs/product/req.md"
commit_all "$rwork" "a requirement on the base"
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -q tierfall
git -C "$rwork" merge -q --no-edit main
write_ws t.md in-progress none $'plan: req\nagent: fable' "- r1: x (fixed)"
commit_all "$rwork" "planning pass at fable"
out="$(jr review | tblock)"
expect "planning pass reviewers run at opus" "docs/handover/t.md [opus" "$out"
expect "planning pass verifier spawns at opus" "verifier.md at opus" "$out"
expect "planning pass names plan-checker's tier" "plan-checker and verifier at opus" "$out"
expect "planning pass names the round cap" "at most 12 review rounds" "$out"
expect "planning pass routes open findings by the rule" "are routed by manager-reference.md, Challenge" "$out"
refute "planning pass sends no plan finding to the PR body" "PR body" "$out"
refute "planning pass is never reviewed at fable" "fable" "$out"
out="$(JOHARNESS_PLANNING_REVIEW_ROUNDS=7 jr review | tblock)"
expect "the round cap is the knob's" "at most 7 review rounds" "$out"
out="$(JOHARNESS_PLANNING_REVIEW_ROUNDS=0 jr review | tblock)"
expect "0 prints as no cap" "no cap on review rounds" "$out"
write_ws t.md in-progress none $'plan: req\nagent: sonnet' "- r1: x (fixed)"
commit_all "$rwork" "planning pass at sonnet"
out="$(jr review | tblock)"
expect "a cheaper planning pass keeps its tier" "docs/handover/t.md [sonnet" "$out"
write_ws t.md in-progress none $'plan: req\nagent: fable' "- r1: x (fixed)"
commit_all "$rwork" "planning pass back at fable"

# The pass adds a plan of the requirement's own stem: still a planning pass,
# since the base has none.
printf -- '---\nplan: req\nagent: fable\n---\n' >"${rwork}/docs/plans/req.md"
commit_all "$rwork" "the pass writes a plan of the requirement's stem"
out="$(jr review | tblock)"
expect "a plan the pass adds keeps it a planning pass" "docs/handover/t.md [opus" "$out"

# That plan on the base: building it is not a planning pass, even once its
# retire deletes the plan file.
git -C "$rwork" checkout -q main
mkdir -p "${rwork}/docs/plans"
printf -- '---\nplan: req\nagent: fable\n---\n' >"${rwork}/docs/plans/req.md"
commit_all "$rwork" "the plan on the base"
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -q -b tierbuild main
write_ws t.md in-progress none $'plan: req\nagent: fable' "- r1: x (fixed)"
commit_all "$rwork" "build a fable plan"
out="$(jr review | tblock)"
expect "a fable plan's build is reviewed at fable" "docs/handover/t.md [fable" "$out"
refute "no cap line outside a planning pass" "planning pass:" "$out"
git -C "$rwork" rm -q "docs/plans/req.md"
commit_all "$rwork" "the build deletes its plan"
out="$(jr review | tblock)"
expect "a deleted base plan does not make a planning pass" "docs/handover/t.md [fable" "$out"
git -C "$rwork" checkout -q main
git -C "$rwork" rm -q -r "docs/product/req.md" "docs/plans/req.md"
commit_all "$rwork" "drop the planning fixtures"
git -C "$rwork" push -q origin main

# Session start says the gate is armed, and says nothing while it is not.
out="$(JOHARNESS_REVIEW=on jr session-start)"
expect "session start announces an armed gate" "Review gate: ON" "$out"
out="$(jr session-start)"
refute "session start silent while the gate is off" "Review gate" "$out"

# --- ci: findings nothing can key on ----------------------------------------
# fb_fix_map attributes a finding by matching `^\+- r[0-9]+:` on the line the
# fix commit ADDED. Nothing checked that the form was written, and a third of
# the record was dark because of it. This stage names them on the branch's own
# diff, and reds ci mid-build so the form is fixed before the retire commit.
# To the NEXT section, not to the first blank line: the stage puts a blank
# line before its summary, and a slice that stops there cuts off the count,
# the valid form and the reason — the three things the plan asks it to print.
ci_ids() { jr ci | awk '/^== finding ids/ { f = 1; next } f && /^== / { exit } f'; }

git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb idlint main
write_ws ids.md review none "" \
  "- r1: a well-formed finding. (fixed)" \
  "- r12: two digits are fine. (fixed)" \
  "- r101: and three — the fix map takes r[0-9]+, not one or two. (fixed)" \
  "- v1: a prefix nobody defined, of the ten one file carried. (fixed)" \
  "- c3: and the other invented one. (fixed)" \
  "- r4 the colon dropped, which is the shape ddc33b3 had fourteen of. (fixed)" \
  "- no id at all, just prose. (fixed)" \
  "- r: an r with no number. (fixed)"
printf 'code\n' >"${rwork}/idlint.txt"
commit_all "$rwork" "record findings in several shapes"

out="$(ci_ids)"
# Named by file AND by the bullet's own text: a count alone tells a session
# there is a problem and not which line to look at.
expect "the stage names the file" "docs/handover/ids.md" "$out"
expect "an invented prefix is named by its own text" \
  "v1: a prefix nobody defined" "$out"
expect "a second invented prefix is named too" "c3: and the other" "$out"
expect "a dropped colon is named" "r4 the colon dropped" "$out"
expect "a bullet with no id at all is named" "no id at all" "$out"
expect "an r with no digits is named" "r: an r with no number" "$out"
# The valid ones are NOT named. A linter that reports its own passes is a
# linter whose output nobody reads to the end.
refute "a one-digit id is not named" "r1: a well-formed" "$out"
refute "a two-digit id is not named" "r12: two digits" "$out"
refute "a three-digit id is not named" "r101: and three" "$out"
expect "the count is exact" "5 finding(s) nothing can key on" "$out"
expect "and the stage prints an example of the valid form" \
  "- r1: <finding> (fixed in <file or commit>)" "$out"
expect "and why it matters, by name" "fb_fix_map" "$out"

# Red mid-build: the branch's own file, fixed before the retire commit.
if ci_rc_review; then
  fail "malformed findings red ci mid-build"
else
  pass "malformed findings red ci mid-build"
fi

# A well-formed file produces nothing but the clean line.
write_ws ids.md review none "" "- r1: the only finding, well formed. (fixed)"
commit_all "$rwork" "a clean review section"
out="$(ci_ids)"
expect "a well-formed review section reports clean" \
  "every finding on this branch carries an id" "$out"
refute "and names no file" "docs/handover/ids.md" "$out"

# A workstream file with no ## Review section at all is silent, not a finding
# with an empty id. The review gate is what asks whether a review happened.
git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb idnoreview main
mkdir -p "${rwork}/docs/handover"
{ printf -- '---\nworkstream: noreview\nstatus: in-progress\npr: none\n---\n\n'
  printf '## Goal\n\nNo review section yet.\n'; } \
  >"${rwork}/docs/handover/noreview.md"
printf 'code\n' >"${rwork}/noreview.txt"
commit_all "$rwork" "a workstream file with no review section"
out="$(ci_ids)"
expect "a file with no review section is clean, not a finding" \
  "every finding on this branch carries an id" "$out"

# THE DIFF, NEVER THE TREE. A branch inherits every workstream file its base
# carries; linting those means naming somebody else's findings on every ci run
# of every branch. review_report next door enumerates with a find over the
# tree — that is the pattern this must not copy.
#
# The branch writes its OWN workstream file here, and that is the whole point.
# An earlier version of this block did not, so the stage printed "no workstream
# file in this branch's diff" and BOTH assertions passed on silence — the
# refute because nothing was named, the expect because nothing was named. The
# fixture could be deleted outright and the suite stayed green. A refute needs
# the stage to be speaking before it means anything.
git -C "$rwork" checkout -q main
write_ws inheritedids.md review none "" "- v9: somebody else's malformed finding. (fixed)"
commit_all "$rwork" "a malformed record lands on the base branch"
git -C "$rwork" push -q origin main
if git -C "$rwork" show "origin/main:docs/handover/inheritedids.md" 2>/dev/null |
  grep -q 'v9: somebody else'; then
  pass "the base branch really carries the inherited malformed finding"
else
  fail "the base branch really carries the inherited malformed finding"
fi
git -C "$rwork" checkout -qb idinherit main
write_ws ownids.md review none "" "- c7: this branch's own malformed finding. (fixed)"
printf 'more\n' >>"${rwork}/idlint.txt"
commit_all "$rwork" "a branch with its own record, inheriting another"
out="$(ci_ids)"
expect "the branch's own malformed finding is named" "c7: this branch" "$out"
refute "an inherited malformed finding is not this branch's to answer for" \
  "v9: somebody else" "$out"
refute "and the inherited file is not even listed" "inheritedids.md" "$out"
expect "the count covers this branch's findings only" \
  "1 finding(s) nothing can key on" "$out"

# A branch that touched no workstream file at all says so, rather than
# reporting the base branch's.
git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb idnone main
printf 'more\n' >>"${rwork}/idlint.txt"
commit_all "$rwork" "code only, no record"
out="$(ci_ids)"
expect "a branch whose own diff carries no workstream file says so" \
  "no workstream file in this branch" "$out"

git -C "$rwork" checkout -q main
git -C "$rwork" rm -q docs/handover/inheritedids.md
commit_all "$rwork" "clean the base branch again"
git -C "$rwork" push -q origin main

# THE RETIRE COMMIT. Step 7 has the pull request's final state delete the
# workstream file, so `ci` runs for the record with the file already gone —
# and a file this branch both added and deleted is absent from
# `git diff base HEAD` entirely. Sourcing the list from the endpoint diff made
# the stage silent at the one moment it is read.
git -C "$rwork" checkout -qb idretire main
write_ws retired.md "done" none "" "- v5: recorded, then the file was retired. (fixed)"
printf 'code\n' >"${rwork}/retire.txt"
commit_all "$rwork" "record findings"
out="$(ci_ids)"
expect "before the retire commit the finding is named" "v5: recorded, then" "$out"
git -C "$rwork" rm -q docs/handover/retired.md
commit_all "$rwork" "Finish ritual: delete the workstream file"
out="$(ci_ids)"
expect "and it is still named after the file is deleted" \
  "v5: recorded, then" "$out"
expect "the retired file is still named as the one carrying it" \
  "docs/handover/retired.md" "$out"

# INDENTED bullets. fb_findings folds a continuation into the bullet above it,
# so a nested `- v2:` reads as part of the previous finding and vanished
# entirely — the stage printed "clean" over a bullet fb_fix_map keys no better
# than a bare one. Folding is right for reading a finding, wrong for counting.
git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb idindent main
mkdir -p "${rwork}/docs/handover"
{ printf -- '---\nworkstream: indent\nstatus: review\npr: none\n---\n\n## Review\n\n'
  printf -- '- r1: a well-formed finding. (fixed)\n'
  printf -- '  - v2: an indented bullet nothing can key on. (fixed)\n'
  printf -- '  a real continuation line, which is not a bullet.\n'; } \
  >"${rwork}/docs/handover/indent.md"
printf 'code\n' >"${rwork}/indent.txt"
commit_all "$rwork" "an indented bullet under Review"
out="$(ci_ids)"
expect "an indented bullet is named" "v2: an indented bullet" "$out"
expect "and is named as indented, with the reason" \
  "the map keys a bullet at column 0 only" "$out"
refute "a real continuation line is not a finding" "a real continuation line" "$out"
refute "the well-formed bullet above it is still not named" \
  "r1: a well-formed" "$out"

# TRUNCATION BY CHARACTER, not by byte. `printf '%.72s'` counts bytes and left
# a lone continuation byte where an em dash straddled the cut — and findings
# here carry em dashes constantly. The dash below starts at character 71, so a
# 72-BYTE slice takes two of its three bytes and a 72-character slice takes it
# whole.
git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb idlong main
mkdir -p "${rwork}/docs/handover"
{ printf -- '---\nworkstream: long\nstatus: review\npr: none\n---\n\n## Review\n\n'
  printf -- '%s%s\n' \
    '- v1: a finding with real words in it and one em dash placed at ' \
    'exactly — where a byte cut lands, plus more. (fixed)'; } \
  >"${rwork}/docs/handover/long.md"
printf 'code\n' >"${rwork}/long.txt"
commit_all "$rwork" "a finding longer than the cut"
# TWO LOCALES, because the cut POINT is locale-dependent and the property is
# not. Bash slices `${x:0:72}` by character in a multibyte locale and by byte
# in C, so the words kept differ between a developer's shell and the CI
# runner's — an earlier version of this case asserted one exact cut and went
# red on GitHub while passing locally. What holds everywhere is that the cut
# lands on a space, so it can never fall inside a multibyte character.
#
# The C locale is the one that broke: there the slice takes two of the em
# dash's three bytes, and only the backoff to the last space saves it. Pinned
# by an exact needle, in a subshell so the locale cannot leak into later cases.
out="$( export LC_ALL=C; ci_ids )"
expect "in a byte locale the cut lands before the multibyte character" \
  "placed at exactly …" "$out"
# And in whatever locale this runner uses, the PROPERTY holds: no partial
# multibyte sequence reaches the output. Counted, not eyeballed — every 0xE2
# lead byte must belong to a complete em dash or a complete ellipsis. A byte
# cut leaves a lead byte with one continuation and no third, so the counts
# disagree there and agree here, in any locale.
#
# "ends on a word character" was the first attempt and was simply wrong: under
# C.UTF-8 the cut lands right after the em dash, which is a whole word.
out="$(ci_ids)"
rv_lead="$(printf '%s' "$out" | LC_ALL=C tr -cd '\342' | wc -c | tr -d ' ')"
rv_whole="$(printf '%s' "$out" |
  LC_ALL=C grep -oF "$(printf '\342\200\224')" | wc -l | tr -d ' ')"
rv_ell="$(printf '%s' "$out" |
  LC_ALL=C grep -oF "$(printf '\342\200\246')" | wc -l | tr -d ' ')"
if [ "$rv_lead" -eq "$((rv_whole + rv_ell))" ] && [ "$rv_ell" -ge 1 ]; then
  pass "no partial multibyte sequence reaches the output"
else
  fail "no partial multibyte sequence reaches the output (${rv_lead} lead bytes, $((rv_whole + rv_ell)) complete)"
fi
git -C "$rwork" checkout -q main
git -C "$rwork" checkout -q idindent

# CONTENT FROM GIT, not from the working tree. A tree read inside a diff walk
# is the bug this stage exists to avoid, and it made the stage contradict git
# outright: an uncommitted `rm` of a file the commits name printed "no
# workstream file in this branch's diff" while git still listed it. Everything
# else in this topic is committed, so this is the only case where the two
# sources can disagree — without it, swapping `git show HEAD:` for `cat` is
# invisible.
rm -f "${rwork}/docs/handover/indent.md"
out="$(ci_ids)"
expect "an uncommitted rm does not blind the stage" "v2: an indented bullet" "$out"
refute "and it does not claim the branch touched no workstream file" \
  "no workstream file in this branch" "$out"
git -C "$rwork" checkout -q -- docs/handover/indent.md
git -C "$rwork" checkout -q main

# --- finding verdicts ------------------------------------------------------
# Step 5 says "Fix them or record why not — never drop silent", and nothing
# enforced it: 155 findings across this repo's history are unmarked. That is
# not tidiness — `feedback` counts every unmarked finding across merged
# history, a count that only ever grows, and this gate is what keeps the
# new count near zero at the one moment it can still be changed.
ci_marks() { jr ci | awk '/^== finding verdicts/ { f = 1; next } f && /^== / { exit } f'; }

git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb markmix main
write_ws marks.md review none "" \
  "- r1: this one was dealt with. (fixed)" \
  "- r2: this one was declined. (wontfix — costs more than it catches)" \
  "- r3: and this one needed nothing. (no change needed)" \
  "- r5: clean pass, deep, no findings (verifier)" \
  "- r4: nobody ever said what came of this one."
printf 'code\n' >"${rwork}/marks.txt"
commit_all "$rwork" "record four findings, one without a verdict"
out="$(ci_marks)"
expect "an unmarked finding is named" "r4: nobody ever said" "$out"
expect "and counted" "1 finding(s) with no verdict" "$out"
# The vocabulary is fb_marker's, not a second spelling of the same verdicts.
# A case that only tested `(fixed` would pass against a gate that counted the
# other two as unmarked and reported 3.
refute "a fixed finding is not unmarked" "r1: this one was dealt with" "$out"
refute "nor a wontfix one" "r2: this one was declined" "$out"
refute "nor a no-change one" "r3: and this one needed nothing" "$out"
# The clean-pass line the handover doc prescribes is itself a verdict.
refute "nor the prescribed clean-pass line" "r5: clean pass" "$out"

# Red mid-build, with the exact fix printed, so the error surfaces before
# the retire commit rather than after it.
expect "it prints an example verdict" "- r2: <finding> (wontfix: <why>)" "$out"
# Each example is a form fb_marker reads as its own verdict. It printed
# `— wontfix: <why>`, which fb_marker reads as unmarked, and gx managers spent
# four ci runs a session finding the spelling (2026-12-02).
rv_fn() { # <fn>... -- <command>: <command> with those functions of joharness.sh
  local fns=() f
  while [ "$1" != "--" ]; do fns+=("$1"); shift; done; shift
  for f in "${fns[@]}"; do
    sed -n "/^${f}() {/,/^}/p" "${ROOT}/joharness.sh"
  done >"${TMP}/rv_fns.sh"
  f="$1"; shift
  # $1.. inside <command> are the arguments after it.
  # shellcheck disable=SC1091
  ( . "${TMP}/rv_fns.sh"; eval "$f" ) 2>&1
}
for rv_want in fixed wontfix no-change; do
  case "$rv_want" in
    fixed) rv_pat='- r1: <finding>' ;;
    wontfix) rv_pat='- r2: <finding>' ;;
    no-change) rv_pat='- r3: <finding>' ;;
  esac
  rv_line="$(printf '%s\n' "$out" | grep -F -- "$rv_pat" | head -n 1)"
  rv_line="${rv_line#*- }"
  # shellcheck disable=SC2016  # rv_fn expands it, not this shell
  expect "the example ${rv_want} line reads as ${rv_want}" "$rv_want" \
    "$(rv_fn fb_marker -- 'fb_marker "$1"' "$rv_line")"
done
if jr ci >/dev/null 2>&1; then
  fail "and ci is RED while the branch is still building"
else
  pass "and ci is RED while the branch is still building"
fi

write_ws marks.md "done" none "" \
  "- r1: this one was dealt with. (fixed)" \
  "- r4: nobody ever said what came of this one."
commit_all "$rwork" "the same branch now says done"
out="$(ci_marks)"
expect "at done the finding is still named" "r4: nobody ever said" "$out"
if jr ci >/dev/null 2>&1; then
  fail "and ci is RED once the branch says done"
else
  pass "and ci is RED once the branch says done"
fi

# Every finding dispositioned is the clean pass, and it says so rather than
# printing nothing — a silent stage is indistinguishable from one that never
# ran, which is the rule the perf stage already applies to its own zeroes.
# Back to `review`, not `done`, for the green case: a branch that says done
# while still carrying its own workstream file is red at the FINISH gate
# whatever this stage thinks, so asserting ci's exit at done would be
# asserting somebody else's verdict. The first version of this case did
# exactly that and failed for a reason that had nothing to do with markers.
write_ws marks.md review none "" \
  "- r1: this one was dealt with. (fixed)" \
  "- r4: and so was this one, in the end. (fixed)"
commit_all "$rwork" "give the last finding a verdict"
out="$(ci_marks)"
expect "a fully dispositioned branch says so" "every finding on this branch says what came of it" "$out"
if jr ci >/dev/null 2>&1; then
  pass "and ci goes green again"
else
  fail "and ci goes green again"
fi

# A verdict on a CONTINUATION line still counts. fb_findings folds a
# continuation into the bullet above it and `fb_collect` applies fb_marker to
# exactly that folded form to produce the count `feedback` reports — so this
# stage must fold too, or it enforces a different number from the one it
# cites. Reading first lines only, it flagged four findings of its own
# workstream file as unmarked while every one of them ended in "(fixed".
#
# Every other case here uses one-line findings, which is why none of them
# caught it. Real findings wrap.
git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb markwrap main
write_ws wrap.md review none "" \
  "- r1: a finding long enough that its verdict lands on the next line,
  which is where a verdict usually goes. (fixed)" \
  "- r2: and one that wraps without ever saying what came of it,
  because the second line is more description."
printf 'code\n' >"${rwork}/wrap.txt"
commit_all "$rwork" "two wrapped findings, one with a verdict"
out="$(ci_marks)"
refute "a verdict on a continuation line counts" "r1: a finding long enough" "$out"
expect "and a wrapped finding with no verdict still does not" \
  "r2: and one that wraps" "$out"
expect "so the count is one, not two" "1 finding(s) with no verdict" "$out"

# THE RETIRE COMMIT, again. The workstream file is deleted in the last commit
# before the pull request opens, which is exactly when this runs for the
# record. Reading the endpoint diff would find nothing and pass over a branch
# that says done and carries an unmarked finding — the one case that matters.
git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb markretire main
write_ws mretire.md "done" none "" \
  "- r1: recorded, then the file was retired, and never answered."
printf 'code\n' >"${rwork}/mretire.txt"
commit_all "$rwork" "record a finding with no verdict"
git -C "$rwork" rm -q docs/handover/mretire.md
git -C "$rwork" commit -qm "Finish ritual: delete the workstream file"
out="$(ci_marks)"
expect "a retired file's findings are still read" "r1: recorded, then the file was retired" "$out"
refute "and the stage does not claim the branch touched none" \
  "no workstream file in this branch" "$out"
if jr ci >/dev/null 2>&1; then
  fail "and ci is RED — the branch retired with an unmarked finding"
else
  pass "and ci is RED — the branch retired with an unmarked finding"
fi

git -C "$rwork" checkout -q main

# THE LEAK ITSELF: status never says done, only review, straight through to
# the retire commit. Before this fix fin_strength only ever returned 'done'
# or 'edge', both read from the TREE via fin_adds_at — and the tree at HEAD
# has nothing once the retire commit runs, so this exact shape merged an
# unmarked finding unchecked (PR 172's r5, "(recorded — the cases were
# written first thereafter)", which fb_marker does not recognise).
git -C "$rwork" checkout -qb markretirereview main
write_ws retireleak.md review none "" \
  "- r1: never dispositioned, and the branch never said done either."
printf 'code\n' >"${rwork}/retireleak.txt"
commit_all "$rwork" "record a finding, status stays review"
git -C "$rwork" rm -q docs/handover/retireleak.md
git -C "$rwork" commit -qm "Finish ritual: delete the workstream file"
out="$(ci_marks)"
expect "the finding from a review-status retire is still read" \
  "r1: never dispositioned" "$out"
if jr ci >/dev/null 2>&1; then
  fail "and ci is RED — review straight to retire, unmarked, must not slip through"
else
  pass "and ci is RED — review straight to retire, unmarked, must not slip through"
fi

git -C "$rwork" checkout -q main

# THE CLEAN RETIRE: every finding dispositioned before the retire commit
# must stay green — the fix must not turn every retirement red, only the
# ones that still owe a verdict.
git -C "$rwork" checkout -qb markretireclean main
write_ws retireclean.md review none "" \
  "- r1: dispositioned before the file ever left. (fixed)"
printf 'code\n' >"${rwork}/retireclean.txt"
commit_all "$rwork" "record a finding, verdict given"
git -C "$rwork" rm -q docs/handover/retireclean.md
git -C "$rwork" commit -qm "Finish ritual: delete the workstream file"
out="$(ci_marks)"
expect "a fully dispositioned branch says so even after retiring" \
  "every finding on this branch says what came of it" "$out"
if jr ci >/dev/null 2>&1; then
  pass "and ci stays green — nothing left undispositioned to red on"
else
  fail "and ci stays green — nothing left undispositioned to red on"
fi

git -C "$rwork" checkout -q main

# --- finding routes --------------------------------------------------------
# chrsctl/gx#1173: a verifier found a defect in pre-existing code, the manager
# wrote `wontfix: outside this plan's Goal, pre-existing; sent as a lead`, the
# lead's stem was no queue item, the orchestrator dropped it, and the finding
# lived on only in the retired workstream file. An out-of-item wontfix must
# name an issue or a plan; the PR body routes nothing (leftover.md).
ci_routes() { jr ci | awk '/^== finding routes/ { f = 1; next } f && /^== / { exit } f'; }

git -C "$rwork" checkout -qb routes main
write_ws routes.md review none "" \
  "- r1: delete_field leaves _chunk rows (verifier) (wontfix: outside this plan's Goal, pre-existing; sent as a lead)" \
  "- r2: a write outside the lock, seen in PR #12 (wontfix: costs more than it catches)" \
  "- r3: a stale cache key (wontfix: pre-existing, filed #41)" \
  "- r4: an old retry loop (wontfix: out of scope, in PR body)" \
  "- r5: a canonical gate let it through (wontfix: canonical's file, pre-existing)" \
  "- r6: an old parser bug (wontfix: predates this change)" \
  "- r7: a dangling citation (wontfix: not part of this plan)" \
  "- r8: a leaked handle (wontfix: pre-existing; see PR #5)" \
  "- r9: a second old bug (wontfix: out of plan scope, flagged in the pull request body)" \
  "- r10: a slow loop (wontfix: not in practice a problem)" \
  "- r11: an old leak (wontfix: pre-existing; same root as r2, see https://github.com/o/r/issues/41)" \
  "- r12: is_passage admits JSON fields (wontfix: plan-literal predicate; narrowing it is a product call — lead to the orchestrator)" \
  "- r13: followup_session PATCHable (wontfix: the model has no read-only field; raised as a lead, not built here)" \
  "- r14: setting never reaches installs (wontfix: true of every plugin-declared setting, not this branch's)" \
  "- r15: a naming nit (wontfix: not the plan's style)" \
  "- r16: an odd guard (wontfix: not built here because the plan's Goal requires it)" \
  "- r17: a battery note (wontfix: a lead dev would fix it, in this plan)" \
  "- r18: a lost hint (wontfix: sent to the orchestrator as a lead)" \
  "- r19: an old race (wontfix: not built here — see lead)" \
  "- r20: a stale flag (wontfix: not this change’s)"
printf 'code\n' >"${rwork}/routes.txt"
commit_all "$rwork" "twenty wontfix findings, twelve routed nowhere"
git -C "$rwork" rm -q docs/handover/routes.md
git -C "$rwork" commit -qm "Finish ritual: delete the workstream file"
out="$(ci_routes)"
expect "an out-of-item wontfix with no route is named, after the retire" \
  "r1: delete_field leaves _chunk rows" "$out"
expect "and counted" "12 out-of-item finding(s) recorded only here" "$out"
# Three more real gx verdicts (2026-10-30/31 scan) the first patterns missed.
expect "a finding sent as a lead to the orchestrator is unrouted" "r12: is_passage admits" "$out"
expect "so is one raised as a lead, not built here" "r13: followup_session" "$out"
expect "and one that is not this branch's" "r14: setting never reaches" "$out"
# And the in-item wordings those patterns must not swallow (verifier, haiku).
refute "not the plan's style is an in-item decline" "r15: a naming nit" "$out"
refute "not built here, because of the plan, is in-item" "r16: an odd guard" "$out"
refute "a lead dev is no lead" "r17: a battery note" "$out"
# False greens the code review found; the guess leans red, never green.
expect "as a lead, after an object" "r18: a lost hint" "$out"
expect "not built here, before a dash" "r19: an old race" "$out"
expect "a curly apostrophe, and the shared targets" "r20: a stale flag" "$out"
# The verifier's wordings: a blacklist of one phrasing lets the next through.
expect "predates is out-of-item" "r6: an old parser bug" "$out"
expect "so is not part of this plan" "r7: a dangling citation" "$out"
expect "a pull request's number is no filed issue" "r8: a leaked handle" "$out"
expect "the pull request body, spelled out, routes nothing" "r9: a second old bug" "$out"
refute "a word only containing a target is no scope claim" "r10: a slow loop" "$out"
refute "an issues URL routes it" "r11: an old leak" "$out"
refute "a description saying outside, or citing a PR, is not the verdict" \
  "r2: a write outside the lock" "$out"
refute "an issue cited in the verdict routes it" "r3: a stale cache key" "$out"
expect "nor does the PR body" "r4: an old retry loop" "$out"
refute "a canonical finding routes through upstream" "r5: a canonical gate" "$out"
out="$(jr ci || :)"
expect "and ci is RED on this stage — the finding would be lost at merge" \
  "finding routes" "$(printf '%s\n' "$out" | grep '^ci: FAIL' || :)"
git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb routesok main
write_ws routesok.md review none "" \
  "- r1: delete_field leaves _chunk rows (verifier) (wontfix: outside this plan's Goal, pre-existing, filed #1173)"
printf 'code\n' >"${rwork}/routesok.txt"
commit_all "$rwork" "the same finding, filed"
out="$(ci_routes)"
expect "a routed branch says so" "every out-of-item finding names where it lives on" "$out"
if jr ci >/dev/null 2>&1; then
  pass "and ci is green"
else
  fail "and ci is green"
fi
git -C "$rwork" checkout -q main

# A body citation routes nothing, whatever the verdict calls the finding: a
# defect or not, filed or not, the clerk plans from issues, never a merged
# pull request body.
git -C "$rwork" checkout -qb routesdef main
write_ws routesdef.md review none "" \
  "- r1: a first old bug (wontfix: pre-existing, reproduces on origin/main, in PR body)" \
  "- r2: an observation (wontfix: pre-existing, a declined design change, in PR body)" \
  "- r3: a non-bug (wontfix: pre-existing, not a defect, in PR body)" \
  "- r4: a flake (wontfix: pre-existing, does not reproduce on origin/main, in PR body)" \
  "- r5: a lost write (wontfix: pre-existing defect, issue_write failed — defect not filed, in PR body)" \
  "- r6: mixed (wontfix: pre-existing, not reproduced but defect confirmed, in PR body)" \
  "- r7: a bug (wontfix: pre-existing bug, reproducible on origin/main, in PR body)" \
  "- r8: clean (wontfix: pre-existing, defect-free, in PR body)"
printf 'code\n' >"${rwork}/routesdef.txt"
commit_all "$rwork" "eight findings cite only the PR body"
out="$(ci_routes)"
expect "a reproduced defect cited PR body is unrouted" "r1: a first old bug" "$out"
expect "and the failure says why" "PR body alone is no route" "$out"
expect "an observation cited PR body is unrouted" "r2: an observation" "$out"
expect "so is one that is not a defect" "r3: a non-bug" "$out"
expect "so is one that does not reproduce" "r4: a flake" "$out"
expect "defect not filed routes nothing" "r5: a lost write" "$out"
expect "a mixed verdict cited PR body is unrouted" "r6: mixed" "$out"
expect "so is a reproducible bug" "r7: a bug" "$out"
expect "so is a defect-free one" "r8: clean" "$out"
git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb routesdef2 main
write_ws routesdef2.md review none "" \
  "- r1: a first old bug (wontfix: pre-existing, reproduces on origin/main, filed #12)" \
  "- r2: a second old bug (wontfix: pre-existing, reproduces on origin/main, in PR body)"
printf 'code\n' >"${rwork}/routesdef2.txt"
commit_all "$rwork" "defect filed, then a second one cites only the PR body"
out="$(ci_routes)"
expect "a second defect cited PR body is unrouted after a filed one" \
  "r2: a second old bug" "$out"
git -C "$rwork" checkout -q main

# Routes are an issue, a plan in HEAD's tree, or a ledger file; a `(no change`
# or Acceptance verdict citing the body is judged too (leftover.md).
# A ledger routes only from the merge base: one this branch adds is read by
# nobody yet.
git -C "$rwork" checkout -q main
mkdir -p "${rwork}/docs/plans"
printf 'ledger\n' >"${rwork}/docs/findings-ledger.md"
printf 'readme\n' >"${rwork}/README.md"
printf 'divergences\n' >"${rwork}/DIVERGENCES.md"
commit_all "$rwork" "ledger files on the base"
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -qb routesbody main
printf 'a plan\n' >"${rwork}/docs/plans/followup.md"
printf 'retired\n' >"${rwork}/docs/plans/RETIRED.md"
printf 'findings\n' >"${rwork}/docs/plans/findings.md"
printf 'new\n' >"${rwork}/docs/new-findings.md"
write_ws routesbody.md review none "" \
  "- r1: a missing test (wontfix: needs a fixture of its own; PR body)" \
  "- r2: odd paging (no change: an observation; PR body)" \
  "- r3: odd paging (No change: an observation, in the pull request body)" \
  "- r4: an old leak (wontfix: pre-existing, plan followup)" \
  "- r5: an old race (wontfix: pre-existing, in PR body, plan \`followup\`)" \
  "- r6: an old bug (wontfix: pre-existing, plan nosuchstem)" \
  "- r7: an old nit (wontfix: pre-existing, plan RETIRED)" \
  "- r8: an old gap (wontfix: pre-existing, in PR body, filed #7)" \
  "- r9: a canonical gate (wontfix: canonical's file, in PR body)" \
  "- r11: a lost write (wontfix: pre-existing defect, defect not filed, in PR body)" \
  "- r12: a subplan followup note (wontfix: pre-existing, see subplan followup)" \
  "- r13: env unset case (wontfix: the plan's acceptance line is not built)" \
  "- r14: env unset case (wontfix: acceptance line not built, filed #9)" \
  "- r15: a known divergence (wontfix: pre-existing, ledger docs/findings-ledger.md)" \
  "- r16: a known divergence (wontfix: pre-existing, ledger docs/nosuch.md)" \
  "- r18: a known divergence (wontfix: pre-existing, in PR body, ledger docs/plans/followup.md)" \
  "- r19: a known divergence (wontfix: pre-existing, in PR body, ledger README.md)" \
  "- r21: a known divergence (wontfix: pre-existing, ledger DIVERGENCES.md)" \
  "- r22: a known divergence (wontfix: pre-existing, in PR body, ledger docs/plans/findings.md)" \
  "- r23: half done (fixed in a.txt; the rest in PR body)" \
  "- r24: a known divergence (wontfix: pre-existing, ledger docs/new-findings.md)" \
  "- r10: clean pass, nothing in the PR body"
printf 'code\n' >"${rwork}/routesbody.txt"
commit_all "$rwork" "body-only findings, plan and ledger routes"
out="$(ci_routes)"
expect "routesbody r1: a wontfix in-item worded, cited PR body, is unrouted" "r1: a missing test" "$out"
expect "routesbody r2: a no change verdict cited PR body is unrouted" "r2: odd paging" "$out"
expect "routesbody r3: so is one capitalised, the body spelled out" "r3: odd paging" "$out"
refute "routesbody r4: a plan in HEAD's tree routes it" "r4: an old leak" "$out"
refute "routesbody r5: a backticked plan routes it beside a body citation" "r5: an old race" "$out"
expect "routesbody r6: a plan with no file is no route" "r6: an old bug" "$out"
expect "routesbody r7: RETIRED is no plan, though its file exists" "r7: an old nit" "$out"
refute "routesbody r8: an issue routes it beside a body citation" "r8: an old gap" "$out"
refute "routesbody r9: a canonical finding is not judged, body cited or not" "r9: a canonical gate" "$out"
expect "routesbody r11: a defect not filed, cited PR body, routes nothing" "r11: a lost write" "$out"
expect "routesbody r12: a word ending in plan names no plan" "r12: a subplan followup" "$out"
expect "routesbody r13: a dropped Acceptance line is a leftover" "r13: env unset case" "$out"
refute "routesbody r14: and routed when it cites an issue" "r14: env unset case" "$out"
refute "routesbody r15: a ledger file on the base routes it" "r15: a known divergence" "$out"
expect "routesbody r16: a ledger with no file is no route" "r16: a known divergence" "$out"
refute "routesbody r10: a clean pass line is never judged" "r10: clean pass" "$out"
expect "routesbody r18: a plan file is no ledger" "r18: a known divergence" "$out"
expect "routesbody r19: README.md is no ledger" "r19: a known divergence" "$out"
refute "routesbody r21: a ledger file name at the root routes it" "r21: a known divergence" "$out"
expect "routesbody r22: a ledger-named file under docs/plans is no ledger" "r22: a known divergence" "$out"
refute "routesbody r23: a fixed line naming the body is not judged" "r23: half done" "$out"
expect "routesbody r24: a ledger this branch adds is no route" "r24: a known divergence" "$out"
expect "routesbody: and the thirteen are counted" "13 out-of-item finding(s) recorded only here" "$out"

# NOT RETIRED: added, deleted by mistake, then RE-ADDED and still present at
# HEAD. fin_retired_own's first draft matched 'added' and 'deleted' as sets
# over the branch's whole history, so this shape — a file that is very much
# present, mid-build — read as retired too. The tree check at the end of
# that function is what this case pins: present at HEAD wins over anything
# the log says happened earlier.
git -C "$rwork" checkout -qb markreadd main
write_ws readd.md review none "" \
  "- r1: still open, and the file never actually left."
printf 'code\n' >"${rwork}/readd.txt"
commit_all "$rwork" "add the workstream file"
git -C "$rwork" rm -q docs/handover/readd.md
commit_all "$rwork" "delete it by mistake"
write_ws readd.md review none "" \
  "- r1: still open, and the file never actually left."
commit_all "$rwork" "put it back — still mid-build"
out="$(ci_marks)"
expect "the finding is read as normal, from the present file" \
  "r1: still open" "$out"
if jr ci >/dev/null 2>&1; then
  fail "and ci is RED mid-build — the unmarked finding is still owed"
else
  pass "and ci is RED mid-build — the unmarked finding is still owed"
fi

git -C "$rwork" checkout -q main

# --- requirement authorship ------------------------------------------------
# Requirements may be written by a session (requester decision 2026-10-08).
# The `== requirement authorship` ci stage that redded an unattended branch
# for adding one is gone, with the boundary narrowed to core paths
# (joharness.sh:protocol_paths) — docs/product/ never was one. These cases
# pin the absence: the stage coming back, its old wording coming back under
# another header, or the red coming back without either, fails here.
# Whole ci output, not one stage's slice: the stage NOT existing is the claim.
ci_out() { jr ci 2>&1 || true; }

git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb reqwrite main
mkdir -p "${rwork}/docs/product"
printf -- '---\nrequirement: selfwritten\npriority: normal\n---\n\n## Goal\nA goal a session set.\n\n## Satisfied when\n\n- something observable.\n' \
  >"${rwork}/docs/product/selfwritten.md"
commit_all "$rwork" "a session writes itself a goal"

# Orchestrated is the only mode, so one run says it: no stage, none of the
# old stage's wording (each refuted, so a partial revival is caught too), and
# ci stays green.
out="$(ci_out)"
refute "ci has no requirement authorship stage" \
  "== requirement authorship" "$out"
refute "nor counts the added requirement as a finding" \
  "requirement(s) ADDED" "$out"
refute "nor says it writes its own finish line" \
  "writes its own finish line" "$out"
if jr ci >/dev/null 2>&1; then
  pass "ci is green with a requirement added"
else
  fail "ci is green with a requirement added"
fi

# EDITING one stays fine: PR 163 annotated a Satisfied when bullet with a
# measured result — a session reporting its own results.
git -C "$rwork" checkout -q main
mkdir -p "${rwork}/docs/product"
printf -- '---\nrequirement: preexisting\npriority: normal\n---\n\n## Goal\nSet by a human.\n\n## Satisfied when\n\n- something observable.\n' \
  >"${rwork}/docs/product/preexisting.md"
commit_all "$rwork" "a goal a human set"
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -qb reqedit main
printf -- '---\nrequirement: preexisting\npriority: normal\n---\n\n## Goal\nSet by a human.\n\n## Satisfied when\n\n- something observable. Measured 2026-08-31: it holds.\n' \
  >"${rwork}/docs/product/preexisting.md"
commit_all "$rwork" "annotate the bullet with a measured result"
if jr ci >/dev/null 2>&1; then
  pass "and ci stays green for an edit"
else
  fail "and ci stays green for an edit"
fi

# A TEMPLATE beside them: green too. The queue hook still excludes it from
# the requirement list; ci has no requirement reader left to disagree.
git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb reqtemplate main
printf -- '---\nrequirement: TEMPLATE\n---\n\n## Goal\nShape only.\n' \
  >"${rwork}/docs/product/TEMPLATE.md"
commit_all "$rwork" "add a requirement template"
out="$(ci_out)"
refute "a TEMPLATE draws no requirement stage either" \
  "== requirement authorship" "$out"

git -C "$rwork" checkout -q main

# --- a shallow root maps nothing ------------------------------------------------
# A cloud checkout is shallow, and git diffs a shallow root against the empty
# tree: every file reads as added, and every id in every workstream file that
# tree carries pairs with all of them. In gx that was ~3900 pairs per id, and
# `feedback` still running at 300 s; skipping the root, 21 s (2026-12-03).
# A hand-written .git/shallow makes B the root of A..C.
rv_sw="${TMP}/rvshallow"
git init -q "$rv_sw"
mkdir -p "${rv_sw}/docs/handover"
printf -- '- r1: old finding. (fixed)\n- r3: another old finding. (fixed)\n' \
  >"${rv_sw}/docs/handover/live.md"
printf 'a\n' >"${rv_sw}/other.sh"
commit_all "$rv_sw" "A"
rv_a="$(git -C "$rv_sw" rev-parse HEAD)"
printf 'b\n' >"${rv_sw}/hot.sh"
commit_all "$rv_sw" "B"
rv_b="$(git -C "$rv_sw" rev-parse HEAD)"
printf 'c\n' >>"${rv_sw}/hot.sh"
printf -- '- r2: new finding. (fixed)\n' >"${rv_sw}/docs/handover/edge.md"
commit_all "$rv_sw" "C"
rv_c="$(git -C "$rv_sw" rev-parse HEAD)"
printf '%s\n' "$rv_b" >"${rv_sw}/.git/shallow"
# Else the refutes below pass on a fixture git does not read as shallow.
expect "the fixture is a shallow repository" "true" \
  "$(git -C "$rv_sw" rev-parse --is-shallow-repository)"
# shellcheck disable=SC2016  # rv_fn expands it, not this shell
out="$(rv_fn shallow_roots_file fb_fix_map -- 'ROOT="$1"; fb_fix_map "$2" "$3"' "$rv_sw" "$rv_a" "$rv_c")"
expect "a real commit past a shallow root still maps" "r2	hot.sh" "$out"
refute "a shallow root maps no id onto the whole tree" "r1	other.sh" "$out"
refute "nor onto the files it touched" "r1	hot.sh" "$out"
# upstream's multi-finding walk reads the same diffs: the root's tree carries
# live.md's r1 and r3, which read as one commit fixing two findings.
# shellcheck disable=SC2016  # rv_fn expands it, not this shell
out="$(rv_fn shallow_roots_file upstream_multi_ids -- 'ROOT="$1"; upstream_multi_ids "$2" "$3"' "$rv_sw" "$rv_a" "$rv_c")"
refute "a shallow root is no multi-finding fix commit" "r1" "$out"
rm -f "${rv_sw}/.git/shallow"

# --- review: an empty diff walks no merged edge ---------------------------------
# Only files in the diff are printed, so with none there is nothing to look
# up. In chrsctl/gx `timeout 120 ./joharness.sh review` on a branch with no
# commits past origin/main hit the timeout, inside that walk (2026-12-03).
git -C "$rv_sw" update-ref refs/remotes/origin/main HEAD
# shellcheck disable=SC2016  # rv_fn expands it, not this shell
out="$(rv_fn review_prior -- 'ROOT="$1"; fb_collect() { echo WALKED; return 1; }; review_prior' "$rv_sw")"
refute "an empty diff walks no merged edge" "WALKED" "$out"
printf 'e\n' >>"${rv_sw}/hot.sh"
commit_all "$rv_sw" "E"
# shellcheck disable=SC2016  # rv_fn expands it, not this shell
out="$(rv_fn review_prior -- 'ROOT="$1"; fb_collect() { echo WALKED; return 1; }; review_prior' "$rv_sw")"
expect "a diff still walks them" "WALKED" "$out"

# --- review: a fixed (verifier) finding owes one re-pass ------------------------
# PR #869 merged with r12-r16 fixed and no re-pass: `ci` checked that a record
# existed, never the count. A pass line (`(verifier) pass over a..b: k findings
# (no change)`) after the last fixed (verifier) line clears the debt. The
# retire commit deletes the workstream file before `finish`, so history is read.
rp_ws() { # <status> <bullets...>
  local st="$1"; shift
  write_ws rp.md "$st" 874 "agent: sonnet" "$@"
}
rp_pass='- r2: (verifier) pass over aaaaaaaa..bbbbbbbb: 0 findings (no change)'
git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb repass
printf 'code\n' >"${rwork}/repass.txt"
rp_ws in-progress '- r1: (verifier) x (fixed)'
commit_all "$rwork" "fix r1"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a fixed (verifier) line with no pass line owes a re-pass" "verifier re-pass owed: r1" "$out"
rp_ws in-progress '- r1: (verifier) x (fixed)' "$rp_pass"
commit_all "$rwork" "pass"
out="$(JOHARNESS_REVIEW=on jr review)"
refute "a pass line after the fix clears the debt" "re-pass owed" "$out"
out="$(ci_marks)"
refute "a pass line does not red finding verdicts" "pass over" "$out"
rp_ws in-progress '- r1: (verifier) x (fixed)' "$rp_pass" '- r3: (verifier) y (fixed)'
commit_all "$rwork" "fix r3"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a fix after the pass owes again, naming the pass" "verifier re-pass owed: r3 fixed since the pass over aaaaaaaa..bbbbbbbb" "$out"
# A finding whose prose QUOTES a pass line is not one: it must not clear the debt.
rp_ws in-progress '- r1: (verifier) pass over aaaaaaaa..bbbbbbbb: 0 findings (no change)' '- r3: (verifier) quotes (verifier) pass over x (fixed)'
commit_all "$rwork" "quoted pass line"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a quoted pass line does not clear the debt" "verifier re-pass owed: r3" "$out"
rp_ws in-progress '- r1: (verifier) x (fixed)' "$rp_pass" '- r3: (verifier) y (fixed)'
commit_all "$rwork" "restore"
# The retire commit: file gone from the tree, history still says owed.
git -C "$rwork" rm -q docs/handover/rp.md
commit_all "$rwork" "retire"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a deleted workstream file still owes (history read)" "verifier re-pass owed: r3" "$out"
out="$(JOHARNESS_REVIEW=on jr ci)"
expect "ci with the gate on names the owed pass" "verifier re-pass owed" "$out"
out="$(JOHARNESS_REVIEW=on jr ci)"
expect "ci is red on an owed re-pass with the gate on" "ci: FAIL" "$(grep -E '^ci: FAIL.*review' <<<"$out")"
out="$(JOHARNESS_REVIEW=off jr ci)"
expect "gate off: ci prints the owed line" "verifier re-pass owed" "$out"
expect "gate off: ci reports it, never blocks" "Reported, not failed" "$out"
refute "gate off: review is not among the failed checks" "ci: FAIL" "$(grep -E '^ci: FAIL.*review' <<<"$out")"
git -C "$rwork" checkout -q main

# --- review: a stacked pull request's merge ref (issue #1000) ------------------
# The base branch's workstream files, and main's merged into the head, are not
# the stacked branch's to answer for.
# <base branch> <file> <status> <bullet>: cut it off main, push it.
rs_base() {
  git -C "$rwork" checkout -q main
  git -C "$rwork" checkout -qb "$1"
  write_ws "$2" "$3" none "agent: sonnet" "$4"
  commit_all "$rwork" "base work on $1"
  git -C "$rwork" push -q origin "$1"
}
# <branch> <from>
rs_head() {
  git -C "$rwork" checkout -qb "$1" "$2"
  printf 'x\n' >"${rwork}/${1}.txt"
  commit_all "$rwork" "stacked work on $1"
}
# <head> <base branch>: `ci` on what `pull_request` checks out.
rs_ref() {
  git -C "$rwork" checkout -q --detach "$2"
  git -C "$rwork" merge -q --no-ff --no-edit "$1"
  RV_BASE_REF="$2" JOHARNESS_REVIEW=on jr ci
  git -C "$rwork" checkout -q "$1"
}
rs_red() { grep -E '^ci: FAIL.*review' <<<"$1"; }

rs_base rsa rsa.md in-progress '- r1: (verifier) x (fixed)'
rs_head rsa-top rsa
out="$(rs_ref rsa-top rsa)"
refute "stacked: the base's fixed finding owes the head no re-pass" "re-pass owed" "$out"
refute "stacked: and review is not red for it" "ci: FAIL" "$(rs_red "$out")"
expect "stacked: the base's file is still listed, as inherited" \
  "docs/handover/rsa.md: inherited" "$out"

rs_base rsb rsb.md review ''
rs_head rsb-top rsb
out="$(rs_ref rsb-top rsb)"
refute "stacked: the base's empty record at the edge reds nothing" "NO findings recorded" "$out"
refute "stacked: and review is green" "ci: FAIL" "$(rs_red "$out")"

# The branch's own file is still owed, retired or not.
rs_head rsb-own rsb
write_ws own.md review none "agent: sonnet" ''
commit_all "$rwork" "the head's own empty record"
out="$(rs_ref rsb-own rsb)"
expect "stacked: the head's own empty record is still red" "ci: FAIL" "$(rs_red "$out")"
rs_head rsa-own rsa
rs_at="$(git -C "$rwork" rev-parse --short=8 HEAD)"
write_ws own.md in-progress none "agent: sonnet" '- r7: (verifier) y (fixed)'
commit_all "$rwork" "the head fixes r7"
git -C "$rwork" rm -q docs/handover/own.md
commit_all "$rwork" "retire"
out="$(rs_ref rsa-own rsa)"
expect "stacked: the head's own retired fix still owes" "verifier re-pass owed: r7" "$out"
expect "stacked: and names the commit before the fix" "merge base ${rs_at}" "$out"

# Its own file is its own however git prints the name, or wherever it was added.
rs_head rsb-utf rsb
write_ws 'café.md' review none "agent: sonnet" ''
commit_all "$rwork" "a non-ascii name"
out="$(rs_ref rsb-utf rsb)"
expect "stacked: the head's own non-ascii file is still red" "ci: FAIL" "$(rs_red "$out")"
rs_head rsb-merge rsb
git -C "$rwork" checkout -qb rsb-side rsb
git -C "$rwork" commit -q --allow-empty -m side
git -C "$rwork" checkout -q rsb-merge
git -C "$rwork" merge -q --no-ff --no-commit rsb-side
write_ws merged.md review none "agent: sonnet" ''
commit_all "$rwork" "a file added in a merge commit"
out="$(rs_ref rsb-merge rsb)"
expect "stacked: a file a merge commit added is still red" "ci: FAIL" "$(rs_red "$out")"

# main gains a file after the stack is cut, and the head merges main.
rs_base rsc rsc.md in-progress '- r1: x (no change)'
rs_head rsc-top rsc
git -C "$rwork" checkout -q main
write_ws rsmain.md in-progress none "agent: sonnet" '- r1: (verifier) x (fixed)'
commit_all "$rwork" "main gains a workstream file"
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -q rsc-top
git -C "$rwork" merge -q --no-ff --no-edit main
out="$(rs_ref rsc-top rsc)"
refute "stacked: a fix main brought owes no re-pass" "re-pass owed" "$out"
expect "stacked: main's file is named as inherited" "docs/handover/rsmain.md: inherited" "$out"

# A main-based merge ref (issue #1011): the retired file is read there too, and
# the merge base named is the branch head's, not the base that moved on.
git -C "$rwork" checkout -q main
rs_head rsm-own main
rs_at="$(git -C "$rwork" rev-parse --short=8 HEAD)"
write_ws own.md in-progress none "agent: sonnet" '- r7: (verifier) y (fixed)'
commit_all "$rwork" "the head fixes r7"
git -C "$rwork" rm -q docs/handover/own.md
commit_all "$rwork" "retire"
git -C "$rwork" checkout -q main
git -C "$rwork" commit -q --allow-empty -m "main moves on"
git -C "$rwork" push -q origin main
out="$(rs_ref rsm-own main)"
expect "main-based merge ref: the head's own retired fix still owes" "verifier re-pass owed: r7" "$out"
expect "main-based merge ref: and names the commit before the fix" "merge base ${rs_at}" "$out"

# The branch merges a main that changed docs/handover/ (issue #1031): its
# retired file is still read, from its own line only, never a side branch's.
# <branch> <own bullets...>: own.md written, retired, not yet merged with main.
rm_own() {
  rs_head "$1" main; shift
  rs_at="$(git -C "$rwork" rev-parse --short=8 HEAD)"
  write_ws own.md in-progress none "agent: sonnet" "$@"
  commit_all "$rwork" "the head's own record"
  git -C "$rwork" rm -q docs/handover/own.md
  commit_all "$rwork" "retire"
}
# <branch> <side bullets...>: a side branch's aside.md, retired there, merged in.
rm_side() {
  local top="$1"; shift
  git -C "$rwork" checkout -qb "${top}-side" main
  write_ws aside.md in-progress none "agent: sonnet" "$@"
  commit_all "$rwork" "the side record"
  git -C "$rwork" rm -q docs/handover/aside.md
  commit_all "$rwork" "the side retires"
  git -C "$rwork" checkout -q "$top"
  git -C "$rwork" merge -q --no-ff --no-edit "${top}-side"
}
# <branch>: main writes a record that sorts before own.md, the branch merges it.
rm_main() {
  git -C "$rwork" checkout -q main
  write_ws amain.md in-progress none "agent: sonnet" "- r1: (verifier) $1 (fixed)"
  commit_all "$rwork" "main changes docs/handover for $1"
  git -C "$rwork" push -q origin main
  git -C "$rwork" checkout -q "$1"
  git -C "$rwork" merge -q --no-ff --no-edit main
}
rm_pass='- r8: (verifier) pass over aaaaaaaa..bbbbbbbb: 0 findings (no change)'

rm_own rmm-own '- r7: (verifier) y (fixed)'
rm_main rmm-own
out="$(JOHARNESS_REVIEW=on jr review)"
expect "after a merge of main: the retired fix still owes" "verifier re-pass owed: r7" "$out"
expect "after a merge of main: and names the commit before the fix" "merge base ${rs_at}" "$out"
out="$(rs_ref rmm-own main)"
expect "after a merge of main, on its merge ref: still owes" "verifier re-pass owed: r7" "$out"

rm_own rmm-clean '- r7: (verifier) y (fixed)' "$rm_pass"
rm_side rmm-clean '- r1: (verifier) x (fixed)'
rm_main rmm-clean
out="$(JOHARNESS_REVIEW=on jr review)"
refute "a merged side branch's fix owes this branch nothing" "re-pass owed" "$out"

rm_own rmm-owes '- r7: (verifier) y (fixed)'
rm_side rmm-owes '- r7: (verifier) x (fixed)' "$rm_pass"
rm_main rmm-owes
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a merged side branch's pass line clears no debt here" "verifier re-pass owed: r7" "$out"
expect "a merged side branch's r7 does not move the merge base" "merge base ${rs_at}" "$out"

# The side record still there, its r7 merged before the branch writes its own.
rs_head rmm-late main
git -C "$rwork" checkout -qb rmm-late-side main
write_ws aside.md in-progress none "agent: sonnet" '- r7: (verifier) x (fixed)' "$rm_pass"
commit_all "$rwork" "the side record"
git -C "$rwork" checkout -q rmm-late
git -C "$rwork" merge -q --no-ff --no-edit rmm-late-side
rs_at="$(git -C "$rwork" rev-parse --short=8 HEAD)"
write_ws own.md in-progress none "agent: sonnet" '- r7: (verifier) y (fixed)'
commit_all "$rwork" "the head's own record"
rm_main rmm-late
out="$(JOHARNESS_REVIEW=on jr review)"
expect "an unretired side record clears no debt here" "verifier re-pass owed: r7" "$out"
expect "a side branch's earlier r7 is not the fix commit" "merge base ${rs_at}" "$out"

# The branch's retire commit deletes the side's and main's records with its own.
git -C "$rwork" rm -q docs/handover/aside.md docs/handover/amain.md docs/handover/own.md
commit_all "$rwork" "retire all three"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a record this line only deleted is not its own" "verifier re-pass owed: r7" "$out"
expect "nor does its deletion move the merge base" "merge base ${rs_at}" "$out"

# A pull of the same branch: another clone's commits are on the second parent.
# <branch> <own bullets> <the clone's bullets>: the clone retires, then the pull.
rm_pull() {
  rs_head "$1" main
  rs_at="$(git -C "$rwork" rev-parse --short=8 HEAD)"
  write_ws own.md in-progress none "agent: sonnet" "$2"
  commit_all "$rwork" "the head's own record"
  [[ "$2" == *'- r7:'* ]] || rs_at="$(git -C "$rwork" rev-parse --short=8 HEAD)"
  git -C "$rwork" checkout -qb "${1}-clone"
  write_ws own.md in-progress none "agent: sonnet" "$3"
  commit_all "$rwork" "the clone's version"
  git -C "$rwork" checkout -q "$1"
  git -C "$rwork" commit -q --allow-empty -m "local work"
}
rm_r7='- r7: (verifier) y (fixed)'

rm_pull rmm-pull "$rm_r7" "${rm_r7}"$'\n'"$rm_pass"
git -C "$rwork" checkout -q rmm-pull-clone
git -C "$rwork" rm -q docs/handover/own.md
commit_all "$rwork" "the clone retires"
git -C "$rwork" checkout -q rmm-pull
git -C "$rwork" merge -q --no-ff --no-edit rmm-pull-clone
out="$(JOHARNESS_REVIEW=on jr review)"
refute "a pass line pulled in with the retire clears the debt" "re-pass owed" "$out"

rm_pull rmm-pullfix '- r1: x (no change)' "$rm_r7"
git -C "$rwork" merge -q --no-ff --no-edit rmm-pullfix-clone
git -C "$rwork" rm -q docs/handover/own.md
commit_all "$rwork" "retire after the pull"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a fix pulled in still owes" "verifier re-pass owed: r7" "$out"
expect "and the merge base is before the pulled fix" "merge base ${rs_at}" "$out"

# Both sides edited the record: the merged file counts, not the newer side.
# <branch> <the clone's bullets> <date of the head's edit> <the shared bullets>
rm_both() {
  rs_head "$1" main
  write_ws own.md in-progress none $'agent: sonnet\nplan: none\nissue: none\nnext: a' "$4"
  commit_all "$rwork" "the shared record"
  git -C "$rwork" checkout -qb "${1}-clone"
  write_ws own.md in-progress none $'agent: sonnet\nplan: none\nissue: none\nnext: a' "$2"
  commit_all "$rwork" "review bullets"
  git -C "$rwork" checkout -q "$1"
  sed -i.bak 's/^status: .*/status: review/' "${rwork}/docs/handover/own.md"
  rm -f "${rwork}/docs/handover/own.md.bak"
  GIT_COMMITTER_DATE="$3" commit_all "$rwork" "an edit elsewhere in the file"
  git -C "$rwork" merge -q --no-ff --no-edit "${1}-clone"
}
for rm_when in "2001-01-01T00:00:00Z" "2037-01-01T00:00:00Z"; do
  rm_n="${rm_when%%-*}"
  rm_both "rmm-bothfix${rm_n}" "$rm_r7" "$rm_when" '- r1: x (no change)'
  out="$(JOHARNESS_REVIEW=on jr review)"
  expect "a clean merge of two edits owes its fix (${rm_n})" "verifier re-pass owed: r7" "$out"
  git -C "$rwork" rm -q docs/handover/own.md
  commit_all "$rwork" "retire"
  out="$(JOHARNESS_REVIEW=on jr review)"
  expect "and still owes it once retired (${rm_n})" "verifier re-pass owed: r7" "$out"
  rm_both "rmm-bothpass${rm_n}" "${rm_r7}"$'\n'"$rm_pass" "$rm_when" "$rm_r7"
  out="$(JOHARNESS_REVIEW=on jr review)"
  refute "a clean merge of two edits keeps its pass line (${rm_n})" "re-pass owed" "$out"
done

# The merge of main itself retires the record.
rs_head rmm-mretire main
write_ws own.md in-progress none "agent: sonnet" "$rm_r7"
commit_all "$rwork" "the head's own record"
git -C "$rwork" checkout -q main
write_ws amain.md in-progress none "agent: sonnet" "- r1: (verifier) mretire (fixed)"
commit_all "$rwork" "main changes docs/handover for rmm-mretire"
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -q rmm-mretire
git -C "$rwork" merge -q --no-ff --no-commit main
git -C "$rwork" rm -qf docs/handover/own.md
commit_all "$rwork" "merge main and retire"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a record retired in a merge commit still owes" "verifier re-pass owed: r7" "$out"

# A merge commit's own add is the branch's (issue #1040). An ordinary commit
# comes first, so the merge's first parent is not the branch's base.
# <branch> <status> <own bullets...>: own.md first written in a merge commit.
rm_added() {
  local top="$1" st="$2"; shift 2
  rs_head "$top" main
  git -C "$rwork" checkout -qb "${top}-side" main
  git -C "$rwork" commit -q --allow-empty -m side
  git -C "$rwork" checkout -q "$top"
  rs_at="$(git -C "$rwork" rev-parse --short=8 HEAD)"
  git -C "$rwork" merge -q --no-ff --no-commit "${top}-side"
  write_ws own.md "$st" none "agent: sonnet" "$@"
  commit_all "$rwork" "a record added in a merge commit"
}
rm_added rmm-addtag review '- r1: x (no change)'
expect "the fixture's record is in a merge commit" "1" \
  "$(git -C "$rwork" rev-list --merges --count main..HEAD)"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a record a merge commit added answers for its tag" \
  "none of them tagged (verifier), and this is the edge" "$out"

rm_added rmm-addfix in-progress "$rm_r7"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a fix in a record a merge commit added owes" "verifier re-pass owed: r7" "$out"
expect "and names the merge's first parent" "merge base ${rs_at}" "$out"
git -C "$rwork" rm -q docs/handover/own.md
commit_all "$rwork" "retire"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "retired, it still owes" "verifier re-pass owed: r7" "$out"
expect "retired, the merge base is still the merge's first parent" "merge base ${rs_at}" "$out"
write_ws own.md in-progress none "agent: sonnet" "$rm_r7"
commit_all "$rwork" "restore"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "restored, the retire commit is not the merge base" "merge base ${rs_at}" "$out"

# Taken over by a merge: the add is on the second parent only.
rs_head rmm-addover main
git -C "$rwork" merge -q --no-ff --no-edit rmm-addfix~2
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a merge-added record taken over still owes" "verifier re-pass owed: r7" "$out"

# The merge that adds the record brings a side record sorting before it.
rs_head rmm-addside main
git -C "$rwork" checkout -qb rmm-addside-side main
write_ws aside.md in-progress none "agent: sonnet" '- r1: x (no change)'
commit_all "$rwork" "the side record"
git -C "$rwork" checkout -q rmm-addside
git -C "$rwork" merge -q --no-ff --no-commit rmm-addside-side
write_ws own.md in-progress none "agent: sonnet" "$rm_r7"
commit_all "$rwork" "a record added in the merge of a side record"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "the merge's own add is read, not the side record it brought" \
  "verifier re-pass owed: r7" "$out"

# A git that refuses --diff-merges= reads the same. At the merge commit itself:
# the later restore lists the file without any merge add.
rm_git="${TMP}/oldgit"
mkdir -p "$rm_git"
{ printf '#!/usr/bin/env bash\nreal=%q\n' "$(command -v git)"
  cat <<'SH'
for a in "$@"; do
  case "$a" in --diff-merges=*) echo "fatal: unrecognized argument: $a" >&2; exit 128 ;; esac
done
exec "$real" "$@"
SH
} >"${rm_git}/git"
chmod +x "${rm_git}/git"
git -C "$rwork" checkout -q --detach rmm-addfix~2
out="$(PATH="${rm_git}:$PATH" JOHARNESS_REVIEW=on jr review)"
expect "a git without --diff-merges reads a merge commit's add" "verifier re-pass owed: r7" "$out"
expect "and names the same merge base" "$(JOHARNESS_REVIEW=on jr review | grep 're-pass owed')" "$out"

# The fix alone written in a merge commit, to a record already there.
rs_head rmm-editfix main
write_ws own.md in-progress none "agent: sonnet" '- r1: x (no change)'
commit_all "$rwork" "the head's own record"
rs_at="$(git -C "$rwork" rev-parse --short=8 HEAD)"
git -C "$rwork" checkout -qb rmm-editfix-side main
git -C "$rwork" commit -q --allow-empty -m side
git -C "$rwork" checkout -q rmm-editfix
git -C "$rwork" merge -q --no-ff --no-commit rmm-editfix-side
write_ws own.md in-progress none "agent: sonnet" '- r1: x (no change)' "$rm_r7"
commit_all "$rwork" "the fix in a merge commit"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a fix recorded only in a merge commit names its first parent" "merge base ${rs_at}" "$out"

# What a merge of main brought is main's: untagged at the edge, and fixed.
rs_head rmm-brought main
git -C "$rwork" checkout -q main
write_ws bmain.md review none "agent: sonnet" '- r1: x (no change)'
write_ws cmain.md in-progress none "agent: sonnet" "$rm_r7"
commit_all "$rwork" "main brings two records"
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -q rmm-brought
git -C "$rwork" merge -q --no-ff --no-edit main
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a record a merge of main brought stays inherited" "none tagged (verifier) — inherited from" "$out"
refute "and answers for no tag" "none of them tagged" "$out"
refute "and a fix in it owes no re-pass" "re-pass owed" "$out"
git -C "$rwork" checkout -q main
git -C "$rwork" rm -q docs/handover/bmain.md docs/handover/cmain.md
commit_all "$rwork" "main drops them"
git -C "$rwork" push -q origin main

# Both sides of a pull retire the record, the stale side last.
# <branch> <the head's bullets> <the shared bullets>
rm_twice() {
  rs_head "$1" main
  write_ws own.md in-progress none "agent: sonnet" "$3"
  commit_all "$rwork" "the shared record"
  git -C "$rwork" checkout -qb "${1}-clone"
  git -C "$rwork" rm -q docs/handover/own.md
  GIT_COMMITTER_DATE="2037-01-01T00:00:00Z" commit_all "$rwork" "the stale side retires"
  git -C "$rwork" checkout -q "$1"
  write_ws own.md in-progress none "agent: sonnet" "$2"
  commit_all "$rwork" "the head's version"
  git -C "$rwork" rm -q docs/handover/own.md
  commit_all "$rwork" "the head retires"
  git -C "$rwork" merge -q --no-ff --no-edit "${1}-clone"
}
rm_twice rmm-twicefix "$rm_r7" '- r1: x (no change)'
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a stale side's later retire hides no debt" "verifier re-pass owed: r7" "$out"
rm_twice rmm-twicepass "${rm_r7}"$'\n'"$rm_pass" "$rm_r7"
out="$(JOHARNESS_REVIEW=on jr review)"
refute "a stale side's later retire makes no debt" "re-pass owed" "$out"

# The stale side merges after the head's fix: carrying a version writes none.
# <branch> <the head's bullets> <the shared bullets>
rm_carry() {
  rs_head "$1" main
  git -C "$rwork" checkout -qb "${1}-clone"
  git -C "$rwork" commit -q --allow-empty -m "the clone's own work"
  git -C "$rwork" checkout -q "$1"
  write_ws own.md in-progress none "agent: sonnet" "$3"
  commit_all "$rwork" "the shared record"
  git -C "$rwork" branch "${1}-pushed"
  write_ws own.md in-progress none "agent: sonnet" "$2"
  commit_all "$rwork" "the head's version"
  git -C "$rwork" checkout -q "${1}-clone"
  GIT_COMMITTER_DATE="2037-01-01T00:00:00Z" \
    git -C "$rwork" merge -q --no-ff --no-edit "${1}-pushed"
  git -C "$rwork" checkout -q "$1"
  git -C "$rwork" rm -q docs/handover/own.md
  commit_all "$rwork" "the head retires"
  git -C "$rwork" merge -q --no-ff --no-commit "${1}-clone" >/dev/null 2>&1 || :
  git -C "$rwork" rm -qf --ignore-unmatch docs/handover/own.md
  commit_all "$rwork" "the pull, the record stays retired"
}
rm_carry rmm-carryfix "$rm_r7" '- r1: x (no change)'
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a stale side's later merge hides no debt" "verifier re-pass owed: r7" "$out"
rm_carry rmm-carrypass "${rm_r7}"$'\n'"$rm_pass" "$rm_r7"
out="$(JOHARNESS_REVIEW=on jr review)"
refute "a stale side's later merge makes no debt" "re-pass owed" "$out"

# Both sides edited and retired, neither saw the other: the head's own counts.
rs_head rmm-apart main
write_ws own.md in-progress none "agent: sonnet" '- r1: x (no change)'
commit_all "$rwork" "the shared record"
git -C "$rwork" checkout -qb rmm-apart-clone
write_ws own.md review none "agent: sonnet" '- r1: x (no change)'
GIT_COMMITTER_DATE="2037-01-01T00:00:00Z" commit_all "$rwork" "the clone's edit"
git -C "$rwork" rm -q docs/handover/own.md
GIT_COMMITTER_DATE="2037-01-01T00:00:00Z" commit_all "$rwork" "the clone retires"
git -C "$rwork" checkout -q rmm-apart
write_ws own.md in-progress none "agent: sonnet" "$rm_r7"
commit_all "$rwork" "the head's version"
git -C "$rwork" rm -q docs/handover/own.md
commit_all "$rwork" "the head retires"
git -C "$rwork" merge -q --no-ff --no-edit rmm-apart-clone
out="$(JOHARNESS_REVIEW=on jr review)"
expect "two sides that never met: the head's own debt stays" "verifier re-pass owed: r7" "$out"

# A clone settled two edits by taking one side whole, retired, and is pulled.
# <branch> <the side taken> <the side dropped>
rm_settled() {
  rs_head "$1" main
  write_ws own.md in-progress none "agent: sonnet" '- r1: x (no change)'
  commit_all "$rwork" "the shared record"
  git -C "$rwork" checkout -qb "${1}-other"
  write_ws own.md in-progress none "agent: sonnet" "$3"
  commit_all "$rwork" "the side dropped"
  git -C "$rwork" checkout -qb "${1}-clone" "$1"
  write_ws own.md in-progress none "agent: sonnet" "$2"
  commit_all "$rwork" "the side taken"
  git -C "$rwork" merge -q --no-ff --no-edit -X ours "${1}-other"
  git -C "$rwork" rm -q docs/handover/own.md
  commit_all "$rwork" "the clone retires"
  git -C "$rwork" checkout -q "$1"
  git -C "$rwork" commit -q --allow-empty -m "local work"
  git -C "$rwork" merge -q --no-ff --no-edit "${1}-clone"
}
rm_settled rmm-settledfix "$rm_r7" '- r2: z (no change)'
out="$(JOHARNESS_REVIEW=on jr review)"
expect "the side a clone's merge took owes" "verifier re-pass owed: r7" "$out"
rm_settled rmm-settledpass "${rm_r7}"$'\n'"$rm_pass" "$rm_r7"
out="$(JOHARNESS_REVIEW=on jr review)"
refute "the side a clone's merge dropped owes nothing" "re-pass owed" "$out"

# The same, the side dropped being the head's own.
# <branch> <the clone's bullets, taken> <the head's, dropped>
rm_overruled() {
  rs_head "$1" main
  write_ws own.md in-progress none "agent: sonnet" '- r1: x (no change)'
  commit_all "$rwork" "the shared record"
  git -C "$rwork" checkout -qb "${1}-clone"
  write_ws own.md in-progress none "agent: sonnet" "$2"
  commit_all "$rwork" "the clone's version"
  git -C "$rwork" checkout -q "$1"
  write_ws own.md in-progress none "agent: sonnet" "$3"
  commit_all "$rwork" "the head's version"
  git -C "$rwork" checkout -q "${1}-clone"
  git -C "$rwork" merge -q --no-ff --no-edit -X ours "$1"
  git -C "$rwork" rm -q docs/handover/own.md
  commit_all "$rwork" "the clone retires"
  git -C "$rwork" checkout -q "$1"
  git -C "$rwork" commit -q --allow-empty -m "local work"
}
rm_overruled rmm-overfix "$rm_r7" '- r2: z (no change)'
git -C "$rwork" merge -q --no-ff --no-edit rmm-overfix-clone
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a clone's merge that dropped the head's version stands" "verifier re-pass owed: r7" "$out"
rm_overruled rmm-overpass "${rm_r7}"$'\n'"$rm_pass" "$rm_r7"
git -C "$rwork" merge -q --no-ff --no-edit rmm-overpass-clone
out="$(JOHARNESS_REVIEW=on jr review)"
refute "and its pass line clears the head's debt" "re-pass owed" "$out"
# The dropped side retires too, then pulls.
rm_overruled rmm-overback '- r2: z (no change)' "$rm_r7"
git -C "$rwork" rm -q docs/handover/own.md
commit_all "$rwork" "the dropped side retires"
git -C "$rwork" merge -q --no-ff --no-edit rmm-overback-clone
out="$(JOHARNESS_REVIEW=on jr review)"
refute "a dropped side that pulls owes nothing" "re-pass owed" "$out"

# A clone that knew the head's newer version kept its own whole, then retired.
# <branch> <the version kept> <the head's newer one, dropped>
rm_refused() {
  rs_head "$1" main
  write_ws own.md in-progress none "agent: sonnet" "$2"
  commit_all "$rwork" "the shared record"
  git -C "$rwork" checkout -qb "${1}-clone"
  git -C "$rwork" commit -q --allow-empty -m "the clone's own work"
  git -C "$rwork" checkout -q "$1"
  write_ws own.md in-progress none "agent: sonnet" "$3"
  commit_all "$rwork" "the head's newer version"
  git -C "$rwork" checkout -q "${1}-clone"
  git -C "$rwork" merge -q --no-ff --no-edit -s ours "$1"
  git -C "$rwork" rm -q docs/handover/own.md
  commit_all "$rwork" "the clone retires"
  git -C "$rwork" checkout -q "$1"
  git -C "$rwork" commit -q --allow-empty -m "local work"
  git -C "$rwork" merge -q --no-ff --no-edit "${1}-clone"
}
rm_refused rmm-refusedpass "$rm_r7" "${rm_r7}"$'\n'"$rm_pass"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a pass line a clone's merge refused clears no debt" "verifier re-pass owed: r7" "$out"
rm_refused rmm-refusedfix '- r1: x (no change)' "$rm_r7"
out="$(JOHARNESS_REVIEW=on jr review)"
refute "a fix a clone's merge refused owes nothing" "re-pass owed" "$out"

# The file still there is what counts, whatever a merge dropped.
# <branch> <the head's bullets, kept> <the clone's, dropped>
rm_kept() {
  rs_head "$1" main
  write_ws own.md in-progress none "agent: sonnet" "$2"
  commit_all "$rwork" "the head's record"
  git -C "$rwork" checkout -qb "${1}-clone"
  write_ws own.md in-progress none "agent: sonnet" "$3"
  commit_all "$rwork" "the clone's version"
  git -C "$rwork" checkout -q "$1"
  git -C "$rwork" merge -q --no-ff --no-edit -s ours "${1}-clone"
}
rm_kept rmm-keptfix "$rm_r7" "${rm_r7}"$'\n'"$rm_pass"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a pass line a merge dropped clears no debt" "verifier re-pass owed: r7" "$out"
rm_kept rmm-keptclean '- r1: x (no change)' "$rm_r7"
out="$(JOHARNESS_REVIEW=on jr review)"
refute "a fix a merge dropped owes nothing" "re-pass owed" "$out"

# main uses the head's file name and retires it, both merged into the branch.
# <branch> <the head's bullets> <main's bullets>
rm_reuse() {
  rm_own "$1" "$2"
  git -C "$rwork" checkout -q main
  write_ws own.md in-progress none "agent: sonnet" "$3"
  commit_all "$rwork" "main uses the name"
  git -C "$rwork" push -q origin main
  git -C "$rwork" checkout -q "$1"
  git -C "$rwork" merge -q --no-ff --no-edit main
  git -C "$rwork" checkout -q main
  git -C "$rwork" rm -q docs/handover/own.md
  commit_all "$rwork" "main retires it"
  git -C "$rwork" push -q origin main
  git -C "$rwork" checkout -q "$1"
  git -C "$rwork" merge -q --no-ff --no-edit main
}
rm_reuse rmm-reusefix "$rm_r7" '- r1: x (no change)'
out="$(JOHARNESS_REVIEW=on jr review)"
expect "main's retired file of the same name hides no debt" "verifier re-pass owed: r7" "$out"
rm_reuse rmm-reusepass "${rm_r7}"$'\n'"$rm_pass" '- r3: (verifier) z (fixed)'
out="$(JOHARNESS_REVIEW=on jr review)"
refute "main's retired file of the same name makes no debt" "re-pass owed" "$out"

# Two clones of the branch both merge main, then meet: main's tip is a second
# merge base, and what it did to the file name says nothing about the branch's.
# <branch>: the stale clone retires and merges main, the other owes r7 and does
# the same; the stale one, checked out, pulls it.
rm_crossmain() {
  git -C "$rwork" checkout -q "$1"
  write_ws own.md in-progress none "agent: sonnet" "- r1: ${1} (no change)"
  commit_all "$rwork" "the shared record"
  git -C "$rwork" checkout -qb "${1}-other"
  write_ws own.md in-progress none "agent: sonnet" "$rm_r7"
  commit_all "$rwork" "the other clone's fix"
  local side
  for side in "${1}-other" "$1"; do
    git -C "$rwork" checkout -q "$side"
    git -C "$rwork" rm -q docs/handover/own.md
    commit_all "$rwork" "${side} retires"
    git -C "$rwork" merge -q --no-ff --no-edit main
  done
  git -C "$rwork" merge -q --no-ff --no-edit "${1}-other"
}
git -C "$rwork" checkout -q main
write_ws own.md in-progress none "agent: sonnet" '- r1: inherited (no change)'
commit_all "$rwork" "main holds a record"
git -C "$rwork" push -q origin main
rs_head rmm-inherited main
git -C "$rwork" checkout -q main
git -C "$rwork" rm -q docs/handover/own.md
commit_all "$rwork" "main retires the inherited record"
git -C "$rwork" push -q origin main
rm_crossmain rmm-inherited
expect "two clones that merged main have two merge bases" "2" \
  "$(git -C "$rwork" merge-base --all rmm-inherited^1 rmm-inherited^2 | grep -c .)"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "main retiring an inherited record hides no debt from two clones" "verifier re-pass owed: r7" "$out"

rs_head rmm-crossreuse main
git -C "$rwork" checkout -q main
write_ws own.md in-progress none "agent: sonnet" '- r1: reused (no change)'
commit_all "$rwork" "main uses the name again"
git -C "$rwork" push -q origin main
rm_crossmain rmm-crossreuse
out="$(JOHARNESS_REVIEW=on jr review)"
expect "main reusing the file name hides no debt from two clones" "verifier re-pass owed: r7" "$out"
git -C "$rwork" checkout -q main
git -C "$rwork" rm -q docs/handover/own.md
commit_all "$rwork" "main retires it again"
git -C "$rwork" push -q origin main

# Three merge bases, each holding a different or older version: the newest one
# is the stale clone's, so the other's fix counts. Dates fix the order git
# lists the bases in.
rs_head rmm-three main
write_ws own.md in-progress none "agent: sonnet" '- r1: a (no change)'
commit_all "$rwork" "the shared record"
git -C "$rwork" checkout -qb rmm-three-b1
GIT_COMMITTER_DATE="2036-01-03T00:00:00Z" git -C "$rwork" commit -q --allow-empty -m "base 1"
git -C "$rwork" checkout -qb rmm-three-b2 rmm-three
write_ws own.md in-progress none "agent: sonnet" '- r1: b (no change)'
commit_all "$rwork" "a second version"
git -C "$rwork" checkout -qb rmm-three-b3
GIT_COMMITTER_DATE="2036-01-02T00:00:00Z" git -C "$rwork" commit -q --allow-empty -m "base 2"
git -C "$rwork" checkout -q rmm-three-b2
write_ws own.md in-progress none "agent: sonnet" '- r1: c (no change)'
GIT_COMMITTER_DATE="2036-01-01T00:00:00Z" commit_all "$rwork" "base 3, a third version"
git -C "$rwork" checkout -qb rmm-three-other rmm-three
for rm_side_at in rmm-three-other rmm-three; do
  git -C "$rwork" checkout -q "$rm_side_at"
  git -C "$rwork" commit -q --allow-empty -m "work on ${rm_side_at}"
  for rm_from in rmm-three-b1 rmm-three-b3 rmm-three-b2; do
    git -C "$rwork" merge -q --no-ff --no-edit "$rm_from"
  done
  if [ "$rm_side_at" = rmm-three-other ]; then
    write_ws own.md in-progress none "agent: sonnet" "$rm_r7"
    commit_all "$rwork" "the other clone's fix"
  fi
  git -C "$rwork" rm -q docs/handover/own.md
  commit_all "$rwork" "${rm_side_at} retires"
done
git -C "$rwork" merge -q --no-ff --no-edit rmm-three-other
expect "the three-base fixture has three merge bases" "3" \
  "$(git -C "$rwork" merge-base --all rmm-three^1 rmm-three^2 | grep -c .)"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "three merge bases hide no debt" "verifier re-pass owed: r7" "$out"

# A branch that took over another's work wrote no record of its own.
rm_own rmm-old "$rm_r7"
rs_head rmm-takeover main
git -C "$rwork" merge -q --no-ff --no-edit rmm-old
rm_main rmm-takeover
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a debt taken over survives a merge of main" "verifier re-pass owed: r7" "$out"
expect "and names the commit before the taken-over fix" "merge base ${rs_at}" "$out"
# Stacked, and main later reuses the head's file name: main's is not the head's.
git -C "$rwork" checkout -q main
git -C "$rwork" checkout -qb rmm-base
printf 'x\n' >"${rwork}/rmm-base.txt"
commit_all "$rwork" "base work"
git -C "$rwork" push -q origin rmm-base
rs_head rmm-name rmm-base
rs_at="$(git -C "$rwork" rev-parse --short=8 HEAD)"
write_ws own.md in-progress none "agent: sonnet" "$rm_r7"
commit_all "$rwork" "the head's own record"
git -C "$rwork" rm -q docs/handover/own.md
commit_all "$rwork" "retire"
git -C "$rwork" checkout -q main
write_ws own.md in-progress none "agent: sonnet" '- r1: x (no change)'
commit_all "$rwork" "main reuses the name"
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -q rmm-name
git -C "$rwork" merge -q --no-ff --no-edit main
out="$(rs_ref rmm-name rmm-base)"
expect "stacked: main's file of the same name clears no debt" "verifier re-pass owed: r7" "$out"
expect "stacked: nor moves the merge base" "merge base ${rs_at}" "$out"

git -C "$rwork" checkout -q main
git -C "$rwork" rm -q docs/handover/amain.md docs/handover/own.md
commit_all "$rwork" "main retires it"
git -C "$rwork" push -q origin main

# Of several records the branch's own is read, whatever sorts first (issue
# #1046). A rename: the new name is the record, before and after it retires.
# <branch> <bullets under the old name> <bullets under the new one>
rn_rename() {
  rs_head "$1" main
  rs_at="$(git -C "$rwork" rev-parse --short=8 HEAD)"
  write_ws own.md in-progress none "agent: sonnet" "$2"
  commit_all "$rwork" "the record"
  git -C "$rwork" mv docs/handover/own.md docs/handover/zown.md
  write_ws zown.md in-progress none "agent: sonnet" "$3"
  commit_all "$rwork" "renamed"
}
rn_r1='- r1: (verifier) x (fixed)'
rn_pass='- r2: (verifier) pass over aaaaaaaa..bbbbbbbb: 0 findings (no change)'
rn_rename rn-pass "$rn_r1" "${rn_r1}"$'\n'"$rn_pass"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "the renamed record is listed" "docs/handover/zown.md [" "$out"
refute "a pass line written with a rename clears the debt" "re-pass owed" "$out"
git -C "$rwork" rm -q docs/handover/zown.md
commit_all "$rwork" "retire"
out="$(JOHARNESS_REVIEW=on jr review)"
refute "the renamed record is retired" "docs/handover/zown.md [" "$out"
refute "and it stays clear once the new name is retired" "re-pass owed" "$out"

rn_rename rn-owes "$rn_r1" "$rn_r1"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a renamed record with no pass line owes" "verifier re-pass owed: r1" "$out"
expect "and the merge base is before the fix, not the rename" "merge base ${rs_at}" "$out"
git -C "$rwork" mv docs/handover/zown.md docs/handover/bown.md
commit_all "$rwork" "renamed again"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "two renames: the merge base is still before the fix" "merge base ${rs_at}" "$out"

# The fix is recorded by the rename commit itself: that commit is in the range.
rn_rename rn-late '- r5: y (no change)' "$rn_r1"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a fix the rename commit recorded: the merge base is its parent" \
  "merge base $(git -C "$rwork" rev-parse --short=8 HEAD^)" "$out"

# The finding moved, but not as one plain rename of one file.
rn_split() { # <branch>: own.md with r1, its commit before the fix in rs_at
  rs_head "$1" main
  rs_at="$(git -C "$rwork" rev-parse --short=8 HEAD)"
  write_ws own.md in-progress none "agent: sonnet" "$rn_r1"
  commit_all "$rwork" "the record"
}
rn_split rn-copy
cp "${rwork}/docs/handover/own.md" "${rwork}/docs/handover/zown.md"
commit_all "$rwork" "copied"
git -C "$rwork" rm -q docs/handover/own.md
commit_all "$rwork" "the old name goes"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a rename in two commits: the merge base is before the fix" "merge base ${rs_at}" "$out"
rn_split rn-both
cp "${rwork}/docs/handover/own.md" "${rwork}/docs/handover/zown.md"
commit_all "$rwork" "copied"
git -C "$rwork" rm -q docs/handover/own.md docs/handover/zown.md
commit_all "$rwork" "retire both"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a copy retired with its original: the merge base is before the fix" "merge base ${rs_at}" "$out"
rn_split rn-reword
git -C "$rwork" mv docs/handover/own.md docs/handover/zown.md
write_ws zown.md review 7 "agent: haiku" '- r1: (verifier) said in other words (fixed)'
commit_all "$rwork" "renamed and reworded"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a rename that reworded the finding: the merge base is before the fix" \
  "merge base ${rs_at}" "$out"

rn_split rn-gap
git -C "$rwork" rm -q docs/handover/own.md
commit_all "$rwork" "the old name goes"
write_ws zown.md in-progress none "agent: sonnet" "$rn_r1"
commit_all "$rwork" "the new name comes"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a rename as delete, then add: the merge base is before the fix" "merge base ${rs_at}" "$out"
rn_split rn-copyword
write_ws zown.md in-progress none "agent: sonnet" '- r1: (verifier) said in other words (fixed)'
commit_all "$rwork" "copied and reworded"
git -C "$rwork" rm -q docs/handover/own.md
commit_all "$rwork" "the old name goes"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a reworded copy, then delete: the merge base is before the fix" "merge base ${rs_at}" "$out"

# Taken over by a merge, then renamed here; or renamed there, before it.
rn_split rn-there
rs_head rn-here main
git -C "$rwork" merge -q --no-ff --no-edit rn-there
git -C "$rwork" mv docs/handover/own.md docs/handover/zown.md
commit_all "$rwork" "renamed after the takeover"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "taken over, then renamed: the merge base is before the fix" "merge base ${rs_at}" "$out"
git -C "$rwork" rm -q docs/handover/zown.md
commit_all "$rwork" "retire"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "and still is once retired" "merge base ${rs_at}" "$out"
rs_head rn-takecopy main
git -C "$rwork" merge -q --no-ff --no-edit rn-there
cp "${rwork}/docs/handover/own.md" "${rwork}/docs/handover/zown.md"
commit_all "$rwork" "copied after the takeover"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "taken over, then copied: the merge base is before the fix" "merge base ${rs_at}" "$out"
rs_head rn-inmerge main
git -C "$rwork" merge -q --no-ff --no-commit rn-there
git -C "$rwork" mv docs/handover/own.md docs/handover/zown.md
commit_all "$rwork" "renamed in the takeover merge"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "renamed in the takeover merge: the merge base is before the fix" "merge base ${rs_at}" "$out"
git -C "$rwork" checkout -q rn-there
git -C "$rwork" mv docs/handover/own.md docs/handover/zown.md
write_ws zown.md in-progress none "agent: sonnet" '- r1: (verifier) said in other words (fixed)'
commit_all "$rwork" "renamed before the takeover"
rs_head rn-after main
git -C "$rwork" merge -q --no-ff --no-edit rn-there
out="$(JOHARNESS_REVIEW=on jr review)"
expect "renamed, then taken over: the merge base is before the fix" "merge base ${rs_at}" "$out"
printf 'x\n' >"${rwork}/docs/handover/README.md"
commit_all "$rwork" "a file there that is no record"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a README added beside it changes nothing" "merge base ${rs_at}" "$out"

# A merged side's record the branch edits last is not the one its line added.
rn_split rn-side
git -C "$rwork" checkout -qb rn-side-other main
write_ws aside.md in-progress none "agent: sonnet" "$rn_r1" "$rn_pass"
commit_all "$rwork" "the side's record"
git -C "$rwork" checkout -q rn-side
git -C "$rwork" merge -q --no-ff --no-edit rn-side-other
write_ws aside.md review 5 "agent: sonnet" "$rn_r1" "$rn_pass"
commit_all "$rwork" "an edit of the side's record"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a side's record edited last clears no debt here" "verifier re-pass owed: r1" "$out"

# An inherited record that sorts first and is edited too is not the branch's.
git -C "$rwork" checkout -q main
write_ws aother.md in-progress none "agent: sonnet" '- r9: (verifier) z (fixed)'
commit_all "$rwork" "main holds another record"
git -C "$rwork" push -q origin main
rs_head rn-other main
write_ws own.md in-progress none "agent: sonnet" "$rn_r1" "$rn_pass"
commit_all "$rwork" "the branch's own record"
write_ws aother.md review 5 "agent: sonnet" '- r9: (verifier) z (fixed)'
commit_all "$rwork" "an edit of the inherited record"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "the inherited record is listed" "docs/handover/aother.md [" "$out"
refute "an edited inherited record's fix is not the branch's debt" "re-pass owed" "$out"

# An inherited record the branch deleted and restored is still not its own.
# <branch>: the branch's own record owes r1.
rn_guise() {
  rs_head "$1" main
  write_ws own.md in-progress none "agent: sonnet" "$rn_r1"
  commit_all "$rwork" "the branch's own record"
}
rn_guise rn-restored
git -C "$rwork" rm -q docs/handover/aother.md
commit_all "$rwork" "the inherited record goes"
git -C "$rwork" checkout -q HEAD^ -- docs/handover/aother.md
commit_all "$rwork" "and is restored"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "an inherited record restored hides no debt" "verifier re-pass owed: r1 " "$out"
# The side's record goes on under the line's own edits, then the inherited one
# is edited last.
rn_guise rn-goes
rs_head rn-goeson main
git -C "$rwork" merge -q --no-ff --no-edit rn-goes
write_ws own.md review 5 "agent: sonnet" "$rn_r1"
commit_all "$rwork" "the side's record goes on"
write_ws aother.md review 5 "agent: sonnet" '- r9: (verifier) z (fixed)'
commit_all "$rwork" "an edit of the inherited record"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a side's record this line goes on with beats an inherited one" \
  "verifier re-pass owed: r1 " "$out"

# The branch fixes a finding in the inherited record, then renames that.
rs_head rn-inhfix main
rs_at="$(git -C "$rwork" rev-parse --short=8 HEAD)"
write_ws aother.md review 5 "agent: sonnet" '- r11: (verifier) w (fixed)'
commit_all "$rwork" "a fix recorded in the inherited record"
git -C "$rwork" mv docs/handover/aother.md docs/handover/zz.md
commit_all "$rwork" "that record renamed"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "an inherited record fixed, then renamed: the merge base is before the fix" \
  "merge base ${rs_at}" "$out"

rs_head rn-inhcopy main
rs_at="$(git -C "$rwork" rev-parse --short=8 HEAD)"
write_ws aother.md review 5 "agent: sonnet" '- r11: (verifier) w (fixed)'
commit_all "$rwork" "a fix recorded in the inherited record"
cp "${rwork}/docs/handover/aother.md" "${rwork}/docs/handover/zz.md"
commit_all "$rwork" "that record copied"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "an inherited record fixed, then copied: the merge base is before the fix" \
  "merge base ${rs_at}" "$out"

# Taken over by a merge, the side having edited the inherited record too.
rn_guise rn-taken
write_ws aother.md review 5 "agent: sonnet" '- r9: (verifier) z (fixed)'
commit_all "$rwork" "an edit of the inherited record"
rs_head rn-taker main
git -C "$rwork" merge -q --no-ff --no-edit rn-taken
out="$(JOHARNESS_REVIEW=on jr review)"
expect "taken over: the record that branch added is read" "verifier re-pass owed: r1 " "$out"

# One commit drops the inherited record and renames the branch's own to text
# closer to it: git pairs the wrong two.
rn_split rn-pair
git -C "$rwork" rm -q docs/handover/aother.md docs/handover/own.md
write_ws zown.md in-progress none "agent: sonnet" "$rn_r1" '- r9: (verifier) z (fixed)' \
  '- r10: (verifier) more text of the other one (fixed)'
commit_all "$rwork" "one dropped, one renamed"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a rename beside a dropped record: the merge base is before the fix" \
  "merge base ${rs_at}" "$out"

rs_head rn-mergeadd main
git -C "$rwork" checkout -qb rn-mergeadd-side main
git -C "$rwork" commit -q --allow-empty -m side
git -C "$rwork" checkout -q rn-mergeadd
git -C "$rwork" merge -q --no-ff --no-commit rn-mergeadd-side
write_ws own.md in-progress none "agent: sonnet" "$rn_r1" "$rn_pass"
commit_all "$rwork" "the branch's own record, in a merge commit"
write_ws aother.md review 5 "agent: sonnet" '- r9: (verifier) z (fixed)'
commit_all "$rwork" "an edit of the inherited record"
out="$(JOHARNESS_REVIEW=on jr review)"
refute "a merge commit's own record still beats an edited inherited one" "re-pass owed" "$out"

rs_head rn-inherited main
write_ws aother.md review 5 "agent: sonnet" '- r9: (verifier) z (fixed)'
commit_all "$rwork" "only an edit of the inherited record"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a branch with no record but the inherited one owes its debt" \
  "verifier re-pass owed: r9" "$out"

# main retires the inherited record the branch edited, and the branch merges
# that: the new merge base no longer holds it, it is still not the branch's.
# <branch> <own bullets...>
rn_gone() {
  local top="$1"; shift
  rs_head "$top" main
  write_ws own.md in-progress none "agent: sonnet" "$@"
  commit_all "$rwork" "the branch's own record"
  write_ws aother.md review 5 "agent: sonnet" '- r9: (verifier) z (fixed)'
  commit_all "$rwork" "an edit of the inherited record"
}
rn_gone rn-gonepass "$rn_r1" "$rn_pass"
rn_gone rn-goneowes "$rn_r1"
git -C "$rwork" checkout -q main
git -C "$rwork" rm -q docs/handover/aother.md
commit_all "$rwork" "main retires it"
git -C "$rwork" push -q origin main
for rn_b in rn-gonepass rn-goneowes; do
  git -C "$rwork" checkout -q "$rn_b"
  git -C "$rwork" merge -q --no-ff --no-edit main >/dev/null 2>&1 || :
  git -C "$rwork" rm -qf --ignore-unmatch docs/handover/aother.md
  commit_all "$rwork" "merge main, its retire stands"
done
git -C "$rwork" checkout -q rn-gonepass
out="$(JOHARNESS_REVIEW=on jr review)"
refute "a record main retired since makes no debt" "re-pass owed" "$out"
git -C "$rwork" checkout -q rn-goneowes
out="$(JOHARNESS_REVIEW=on jr review)"
expect "nor hides the branch's own" "verifier re-pass owed: r1" "$out"

# Stacked: main's record came with a merge, so the stack's merge base lacks it.
rs_base rnb rnb.md in-progress '- r1: x (no change)'
rs_head rnb-top rnb
write_ws own.md in-progress none "agent: sonnet" "$rn_r1" "$rn_pass"
commit_all "$rwork" "the head's own record"
git -C "$rwork" checkout -q main
write_ws aother.md in-progress none "agent: sonnet" '- r9: (verifier) z (fixed)'
commit_all "$rwork" "main gains another record"
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -q rnb-top
git -C "$rwork" merge -q --no-ff --no-edit main
write_ws aother.md review 5 "agent: sonnet" '- r9: (verifier) z (fixed)'
commit_all "$rwork" "an edit of main's record"
out="$(rs_ref rnb-top rnb)"
expect "stacked: main's edited record is listed" "docs/handover/aother.md [" "$out"
refute "stacked: main's edited record is not the head's debt" "re-pass owed" "$out"
git -C "$rwork" checkout -q main
git -C "$rwork" rm -q docs/handover/aother.md
commit_all "$rwork" "main retires it again"
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -q rnb-top
git -C "$rwork" merge -q --no-ff --no-edit main >/dev/null 2>&1 || :
git -C "$rwork" rm -qf --ignore-unmatch docs/handover/aother.md
commit_all "$rwork" "merge main, its retire stands"
out="$(rs_ref rnb-top rnb)"
refute "stacked: a record main retired since makes no debt" "re-pass owed" "$out"
git -C "$rwork" checkout -q main

# Every record that can hold the branch's findings is read, not one pick (issue
# #1077).
git -C "$rwork" checkout -q main
write_ws aother.md in-progress none "agent: sonnet" '- r9: z (no change)'
commit_all "$rwork" "main holds a record with no debt"
git -C "$rwork" push -q origin main

rn_split rs2-guise
git -C "$rwork" mv docs/handover/aother.md docs/handover/zz.md
commit_all "$rwork" "the inherited record renamed"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "an inherited record under a new name hides no debt" "verifier re-pass owed: r1 " "$out"
expect "and the owed line names the record that owes" "merge base ${rs_at} (docs/handover/own.md)" "$out"

rn_split rs2-two
write_ws two.md in-progress none "agent: sonnet" '- r1: y (no change)'
commit_all "$rwork" "a second record"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a second record of the branch hides no debt" "verifier re-pass owed: r1 " "$out"
git -C "$rwork" rm -q docs/handover/own.md docs/handover/two.md
commit_all "$rwork" "retire both"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "nor once both are retired" "verifier re-pass owed: r1 " "$out"

# Two that owe: a line each, and a pass line clears its own record only.
rn_split rs2-each
rs_mid="$(git -C "$rwork" rev-parse --short=8 HEAD)"
write_ws two.md in-progress none "agent: sonnet" '- r4: (verifier) y (fixed)'
commit_all "$rwork" "a second record that owes"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "two records that owe: the first's line" "merge base ${rs_at} (docs/handover/own.md)" "$out"
expect "two records that owe: the second's line" "merge base ${rs_mid} (docs/handover/two.md)" "$out"
write_ws two.md in-progress none "agent: sonnet" '- r4: (verifier) y (fixed)' \
  '- r5: (verifier) pass over aaaaaaaa..bbbbbbbb: 0 findings (no change)'
commit_all "$rwork" "the second's pass"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a pass line leaves the other record's debt" "verifier re-pass owed: r1 " "$out"
refute "and clears its own" "verifier re-pass owed: r4" "$out"

rn_split rs2-clone
git -C "$rwork" checkout -qb rs2-clone-other
git -C "$rwork" mv docs/handover/own.md docs/handover/zown.md
write_ws zown.md in-progress none "agent: sonnet" "$rn_r1" "$rn_pass"
commit_all "$rwork" "the clone renames it and records the pass"
git -C "$rwork" checkout -q rs2-clone
git -C "$rwork" merge -q --no-ff --no-edit rs2-clone-other
out="$(JOHARNESS_REVIEW=on jr review)"
refute "a rename pulled from a clone: its pass line counts" "re-pass owed" "$out"

# A rename in two commits, the pass line under the new name: the old one is
# gone, so nothing could clear it there.
rn_split rs2-copypass
cp "${rwork}/docs/handover/own.md" "${rwork}/docs/handover/zown.md"
commit_all "$rwork" "copied"
git -C "$rwork" rm -q docs/handover/own.md
commit_all "$rwork" "the old name goes"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "copied, then the old name dropped: the debt goes on" "verifier re-pass owed: r1 " "$out"
refute "in one line, the living record's" "(docs/handover/own.md)" "$out"
write_ws zown.md in-progress none "agent: sonnet" "$rn_r1" "$rn_pass"
commit_all "$rwork" "the pass, under the new name"
out="$(JOHARNESS_REVIEW=on jr review)"
refute "and its pass line clears it" "re-pass owed" "$out"
rn_split rs2-gappass
git -C "$rwork" rm -q docs/handover/own.md
commit_all "$rwork" "the old name goes"
write_ws zown.md in-progress none "agent: sonnet" "$rn_r1" "$rn_pass"
commit_all "$rwork" "the new name comes, passed"
git -C "$rwork" rm -q docs/handover/zown.md
commit_all "$rwork" "retire"
out="$(JOHARNESS_REVIEW=on jr review)"
refute "dropped, then added under a new name: its pass line counts" "re-pass owed" "$out"
# The living record's finding is reworded later: still its own to answer for.
rn_split rs2-copyedit
cp "${rwork}/docs/handover/own.md" "${rwork}/docs/handover/zown.md"
commit_all "$rwork" "copied"
git -C "$rwork" rm -q docs/handover/own.md
commit_all "$rwork" "the old name goes"
write_ws zown.md in-progress none "agent: sonnet" '- r1: (verifier) x (fixed: guard added)' "$rn_pass"
commit_all "$rwork" "reworded and passed"
out="$(JOHARNESS_REVIEW=on jr review)"
refute "reworded after a rename in two commits: its pass line clears it" "re-pass owed" "$out"
# Then renamed and reworded at once: that name is gone too, and carried it.
rn_split rs2-copychain
cp "${rwork}/docs/handover/own.md" "${rwork}/docs/handover/zown.md"
commit_all "$rwork" "copied"
git -C "$rwork" rm -q docs/handover/own.md
commit_all "$rwork" "the old name goes"
git -C "$rwork" mv docs/handover/zown.md docs/handover/fin.md
write_ws fin.md in-progress none "agent: sonnet" '- r1: (verifier) x (fixed: guard added)' "$rn_pass"
commit_all "$rwork" "renamed, reworded and passed"
out="$(JOHARNESS_REVIEW=on jr review)"
refute "renamed twice, reworded the second time: the pass line clears it" "re-pass owed" "$out"
# The new name comes first, the finding a commit later.
rn_split rs2-gaplater
git -C "$rwork" rm -q docs/handover/own.md
commit_all "$rwork" "the old name goes"
write_ws zown.md in-progress none "agent: sonnet" '- r9: q (no change)'
commit_all "$rwork" "the new name comes"
write_ws zown.md in-progress none "agent: sonnet" "$rn_r1"
commit_all "$rwork" "then the finding"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "the finding moved a commit later: the new name owes" "(docs/handover/zown.md)" "$out"
refute "and the old one does not" "(docs/handover/own.md)" "$out"
write_ws zown.md in-progress none "agent: sonnet" "$rn_r1" "$rn_pass"
commit_all "$rwork" "and the pass"
out="$(JOHARNESS_REVIEW=on jr review)"
refute "and its pass line clears it" "re-pass owed" "$out"
# Moved into an inherited record. The pick, no record of its own beside it: it
# is read, so it answers. Not read: the debt stays where it was.
rs_head rs2-topick main
git -C "$rwork" checkout -qb rs2-topick-side
write_ws aside.md in-progress none "agent: sonnet" "$rn_r1"
commit_all "$rwork" "a side's record"
git -C "$rwork" checkout -q rs2-topick
git -C "$rwork" merge -q --no-ff --no-edit rs2-topick-side
git -C "$rwork" rm -q docs/handover/aside.md
write_ws aother.md in-progress none "agent: sonnet" "$rn_r1"
commit_all "$rwork" "moved into the inherited record"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "moved into the inherited record that is read: that one owes" "(docs/handover/aother.md)" "$out"
write_ws aother.md in-progress none "agent: sonnet" "$rn_r1" "$rn_pass"
commit_all "$rwork" "and passed there"
out="$(JOHARNESS_REVIEW=on jr review)"
refute "and its pass line clears it" "re-pass owed" "$out"
rn_split rs2-unread
write_ws two.md in-progress none "agent: sonnet" '- r4: y (no change)'
commit_all "$rwork" "a second record"
git -C "$rwork" rm -q docs/handover/own.md
write_ws aother.md in-progress none "agent: sonnet" "$rn_r1"
commit_all "$rwork" "moved into an inherited record nobody reads"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "moved into an inherited record that is not read: still owed" "verifier re-pass owed: r1 " "$out"
# Two copies dropped one after the other, a stale clone having edited the first.
rn_split rs2-mutual
cp "${rwork}/docs/handover/own.md" "${rwork}/docs/handover/two.md"
commit_all "$rwork" "copied"
git -C "$rwork" checkout -qb rs2-mutual-side
write_ws own.md in-progress none "agent: sonnet" "$rn_r1" '- r5: note (no change)'
commit_all "$rwork" "the stale clone's note"
git -C "$rwork" checkout -q rs2-mutual
git -C "$rwork" rm -q docs/handover/own.md
commit_all "$rwork" "the first goes"
git -C "$rwork" rm -q docs/handover/two.md
commit_all "$rwork" "the second goes"
git -C "$rwork" merge -q --no-ff --no-edit rs2-mutual-side >/dev/null 2>&1 || :
git -C "$rwork" rm -qf --ignore-unmatch docs/handover/own.md
commit_all "$rwork" "merge the clone, the retire stands"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "two dropped copies never excuse each other" "verifier re-pass owed: r1 " "$out"
# Not the same finding = not a rename: the dropped record still owes.
rn_split rs2-dropped
write_ws two.md in-progress none "agent: sonnet" '- r1: (verifier) y (fixed)' "$rn_pass"
commit_all "$rwork" "a second record with an r1 of its own"
git -C "$rwork" rm -q docs/handover/own.md
commit_all "$rwork" "the first is dropped"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a record dropped beside another's pass still owes" "(docs/handover/own.md)" "$out"

# A side's record merged in alive is this branch's to answer for.
rs_head rs2-live main
git -C "$rwork" checkout -qb rs2-live-side
write_ws aside.md in-progress none "agent: sonnet" "$rn_r1"
commit_all "$rwork" "the side's record owes"
git -C "$rwork" checkout -q rs2-live
write_ws own.md in-progress none "agent: sonnet" '- r1: y (no change)'
commit_all "$rwork" "the branch's own record"
git -C "$rwork" merge -q --no-ff --no-edit rs2-live-side
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a side's record merged in alive owes" "(docs/handover/aside.md)" "$out"

# <branch> <zz.md's extra text above ## Review> <zz.md's bullet>
rs2_reword() {
  rs_head "$1" main
  rs_at="$(git -C "$rwork" rev-parse --short=8 HEAD)"
  printf -- '- r11: (verifier) w (fixed)\n' >>"${rwork}/docs/handover/aother.md"
  commit_all "$rwork" "a fix recorded in the inherited record"
  printf -- '---\nworkstream: zz\nstatus: in-progress\npr: none\n---\n\n%s## Review\n\n%s\n' \
    "$2" "$3" >"${rwork}/docs/handover/zz.md"
  commit_all "$rwork" "the finding in a second record"
}
rs2_reword rs2-reword '' '- r11: (verifier) w (fixed: guard added)'
out="$(JOHARNESS_REVIEW=on jr review)"
expect "reworded beside its original: the merge base is before the fix" "merge base ${rs_at}" "$out"
rs2_reword rs2-notes $'## Notes\n\n- r11: unrelated\n\n' '- r11: (verifier) w (fixed)'
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a bullet of the same id outside ## Review moves no merge base" "merge base ${rs_at}" "$out"

# One finding written on two lines of history: the merge base is before both,
# whichever was first. <branch> <bullet> [<own.md's text above ## Review>]: the
# side writes first and passed.
rs2_parallel() {
  rs_head "$1" main
  rs_at="$(git -C "$rwork" rev-parse --short=8 HEAD)"
  git -C "$rwork" checkout -qb "${1}-side"
  GIT_COMMITTER_DATE="2036-01-01T00:00:00Z" git -C "$rwork" commit -q --allow-empty -m "side work"
  write_ws aside.md in-progress none "agent: sonnet" "$2" "$rn_pass"
  GIT_COMMITTER_DATE="2036-01-02T00:00:00Z" commit_all "$rwork" "the side writes it"
  git -C "$rwork" checkout -q "$1"
  GIT_COMMITTER_DATE="2036-01-03T00:00:00Z" git -C "$rwork" commit -q --allow-empty -m "more work"
  mkdir -p "${rwork}/docs/handover"
  printf -- '---\nworkstream: own\nstatus: in-progress\npr: none\n---\n\n%s## Review\n\n%s\n' \
    "${3:-}" "$2" >"${rwork}/docs/handover/own.md"
  GIT_COMMITTER_DATE="2036-01-04T00:00:00Z" commit_all "$rwork" "the branch writes it"
  GIT_COMMITTER_DATE="2036-01-05T00:00:00Z" \
    git -C "$rwork" merge -q --no-ff --no-edit "${1}-side"
}
rs2_parallel rs2-parallel "$rn_r1"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "parallel writes: the merge base is before both" "merge base ${rs_at}" "$out"
rs2_parallel rs2-wrapped $'- r1: (verifier) a finding too long\n  for one line (fixed)'
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a wrapped finding is searched as it is written" "merge base ${rs_at}" "$out"

rs2_parallel rs2-parnotes "$rn_r1" $'## Notes\n\n- r1: unrelated\n\n'
out="$(JOHARNESS_REVIEW=on jr review)"
expect "the searched line is the finding's, not a note's of the same id" "merge base ${rs_at}" "$out"

rs_head rs2-noid main
write_ws own.md in-progress none "agent: sonnet" '- (verifier) x (fixed)'
commit_all "$rwork" "a finding with no id"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a finding with no id: the plain merge base" \
  "merge base $(git -C "$rwork" rev-parse --short=8 "$(git -C "$rwork" merge-base HEAD origin/main)")" "$out"

# main retires the one record the branch wrote in, in a merge that also brings
# main's next record: no rename, so the debt stands.
rs_head rs2-mainswap main
write_ws aother.md review 5 "agent: sonnet" '- r9: (verifier) z (fixed)'
commit_all "$rwork" "a fix recorded in the inherited record"
git -C "$rwork" checkout -q main
git -C "$rwork" rm -q docs/handover/aother.md
write_ws amain.md in-progress none "agent: sonnet" '- r1: x (no change)'
commit_all "$rwork" "main retires it and holds the next"
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -q rs2-mainswap
git -C "$rwork" merge -q --no-ff --no-edit main >/dev/null 2>&1 || :
git -C "$rwork" rm -qf --ignore-unmatch docs/handover/aother.md
commit_all "$rwork" "merge main, its retire stands"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "main's next record supersedes no record of the branch" "verifier re-pass owed: r9" "$out"
git -C "$rwork" checkout -q main
git -C "$rwork" rm -q docs/handover/amain.md
commit_all "$rwork" "main retires that too"
git -C "$rwork" push -q origin main

# Not stacked: an inherited empty record on main reads as it always did.
git -C "$rwork" checkout -q main
write_ws rsempty.md review none "agent: sonnet" ''
commit_all "$rwork" "main holds an unreviewed record"
git -C "$rwork" push -q origin main
rs_head rsd main
out="$(JOHARNESS_REVIEW=on jr ci)"
expect "on main's base an inherited empty record still reds" "ci: FAIL" "$(rs_red "$out")"
git -C "$rwork" checkout -q main

# --- review: the three finding lints on a merge ref (issue #1012) --------------
# A branch answers for its own findings, all of them: not the stacked base's,
# and not fewer because the merge ref's base parent hides a retired file.
fl_red() { # <name> <output> <stage...>
  local name="$1" got="$2" stage; shift 2
  for stage in "$@"; do
    expect "${name}: ${stage} is red" "${stage}" "$(grep -E '^ci: FAIL' <<<"$got")"
  done
}
# One finding with no id and no verdict; one `lint_finding_routes` reds.
fl_ids='- a finding with no id'
fl_route='- r2: y (wontfix: pre-existing)'

rs_base fla fla.md in-progress "${fl_ids}"$'\n'"${fl_route}"
rs_head fla-top fla
out="$(rs_ref fla-top fla)"
for stage in 'finding ids' 'finding verdicts' 'finding routes'; do
  refute "stacked: the base's findings leave ${stage} green" "${stage}" \
    "$(grep -E '^ci: FAIL' <<<"$out")"
done

rs_head fla-own fla
write_ws flown.md in-progress none "agent: sonnet" "${fl_ids}"$'\n'"${fl_route}"
commit_all "$rwork" "the head's own findings"
out="$(rs_ref fla-own fla)"
fl_red "stacked: the head's own file" "$out" 'finding ids' 'finding verdicts' 'finding routes'
git -C "$rwork" rm -q docs/handover/flown.md
commit_all "$rwork" "retire"
out="$(rs_ref fla-own fla)"
fl_red "stacked: the head's own retired file" "$out" 'finding ids' 'finding verdicts' 'finding routes'

# main's own findings, merged into a stacked head, are not the head's.
rs_base flc flc.md in-progress '- r1: x (no change)'
rs_head flc-top flc
git -C "$rwork" checkout -q main
write_ws flbad.md in-progress none "agent: sonnet" "${fl_ids}"$'\n'"${fl_route}"
commit_all "$rwork" "main gains bad findings"
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -q flc-top
git -C "$rwork" merge -q --no-ff --no-edit main
out="$(rs_ref flc-top flc)"
for stage in 'finding ids' 'finding verdicts' 'finding routes'; do
  refute "stacked: main's findings leave ${stage} green" "${stage}" \
    "$(grep -E '^ci: FAIL' <<<"$out")"
done
git -C "$rwork" checkout -q main
git -C "$rwork" rm -q docs/handover/flbad.md
commit_all "$rwork" "main retires them"
git -C "$rwork" push -q origin main

# Nor is a file main's own merge commit added.
rs_base fld fld.md in-progress '- r1: x (no change)'
rs_head fld-top fld
git -C "$rwork" checkout -qb fld-side main
git -C "$rwork" commit -q --allow-empty -m side
git -C "$rwork" checkout -q main
git -C "$rwork" merge -q --no-ff --no-commit fld-side
write_ws flmm.md in-progress none "agent: sonnet" "${fl_ids}"$'\n'"${fl_route}"
commit_all "$rwork" "main's merge commit adds bad findings"
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -q fld-top
git -C "$rwork" merge -q --no-ff --no-edit main
out="$(rs_ref fld-top fld)"
for stage in 'finding ids' 'finding verdicts' 'finding routes'; do
  refute "stacked: main's merge-commit add leaves ${stage} green" "${stage}" \
    "$(grep -E '^ci: FAIL' <<<"$out")"
done
git -C "$rwork" checkout -q main
git -C "$rwork" rm -q docs/handover/flmm.md
commit_all "$rwork" "main retires it"
git -C "$rwork" push -q origin main

# main moves on, so the merge ref is a real merge; the head retired its file.
git -C "$rwork" checkout -qb flm
write_ws flmain.md in-progress none "agent: sonnet" "${fl_ids}"$'\n'"${fl_route}"
commit_all "$rwork" "own findings"
git -C "$rwork" rm -q docs/handover/flmain.md
commit_all "$rwork" "retire"
git -C "$rwork" checkout -q main
printf 'y\n' >"${rwork}/flmoved.txt"
commit_all "$rwork" "main moves on"
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -q --detach main
git -C "$rwork" merge -q --no-ff --no-edit flm
out="$(RV_BASE_REF=main JOHARNESS_REVIEW=on jr ci)"
fl_red "main merge ref: a retired file" "$out" 'finding ids' 'finding verdicts' 'finding routes'
git -C "$rwork" checkout -q main

# The head merges main after main gained another workstream file: path
# simplification must not drop the head's own commits (issue #1027).
git -C "$rwork" checkout -qb flr main
write_ws flrown.md in-progress none "agent: sonnet" "${fl_ids}"$'\n'"${fl_route}"
commit_all "$rwork" "own findings"
git -C "$rwork" rm -q docs/handover/flrown.md
commit_all "$rwork" "retire"
git -C "$rwork" checkout -q main
write_ws flrmain.md in-progress none "agent: sonnet" '- r1: x (no change)'
commit_all "$rwork" "main gains another workstream file"
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -q flr
git -C "$rwork" merge -q --no-ff --no-edit main
out="$(JOHARNESS_REVIEW=on jr ci)"
fl_red "main merged: the head's own retired file" "$out" 'finding ids' 'finding verdicts' 'finding routes'
git -C "$rwork" checkout -q main
git -C "$rwork" rm -q docs/handover/flrmain.md
commit_all "$rwork" "main retires it"
git -C "$rwork" push -q origin main

# A non-ASCII workstream name owes its re-pass like any other.
git -C "$rwork" checkout -qb fl-utf main
write_ws 'café.md' in-progress none "agent: sonnet" '- r7: (verifier) y (fixed)'
commit_all "$rwork" "a fixed finding in a non-ascii file"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a non-ascii workstream name owes a re-pass" "verifier re-pass owed: r7" "$out"
git -C "$rwork" checkout -q main

# The tag gate reads the file as this branch's own, not inherited (issue #1028).
git -C "$rwork" checkout -qb fl-utf-tag main
write_ws 'café.md' review none "agent: sonnet" '- r1: x (no change)'
commit_all "$rwork" "an untagged finding in a non-ascii file"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "a non-ascii workstream name owes its verifier tag" \
  "none of them tagged (verifier), and this is the edge" \
  "$(awk '/^  docs\/handover\//{f=/caf/} f' <<<"$out")"
git -C "$rwork" checkout -q main

# A file first added in a merge commit is the branch's own (issue #1028).
git -C "$rwork" checkout -qb fl-merge main
git -C "$rwork" checkout -qb fl-merge-side main
git -C "$rwork" commit -q --allow-empty -m side
git -C "$rwork" checkout -q fl-merge
git -C "$rwork" merge -q --no-ff --no-commit fl-merge-side
write_ws flevil.md in-progress none "agent: sonnet" "${fl_ids}"$'\n'"${fl_route}"
commit_all "$rwork" "a file added in a merge commit"
out="$(JOHARNESS_REVIEW=on jr ci)"
fl_red "a file a merge commit added" "$out" 'finding ids' 'finding verdicts' 'finding routes'
# Still read once it is retired and a merge of main brought a record (#1027).
git -C "$rwork" rm -q docs/handover/flevil.md
commit_all "$rwork" "retire"
git -C "$rwork" checkout -q main
write_ws flnext.md in-progress none "agent: sonnet" '- r1: x (no change)'
commit_all "$rwork" "main gains a record"
git -C "$rwork" push -q origin main
git -C "$rwork" checkout -q fl-merge
git -C "$rwork" merge -q --no-ff --no-edit main
out="$(JOHARNESS_REVIEW=on jr ci)"
fl_red "a merge commit's add, retired, after main" "$out" 'finding ids' 'finding verdicts' 'finding routes'
git -C "$rwork" checkout -q main
git -C "$rwork" rm -q docs/handover/flnext.md
commit_all "$rwork" "main retires it"
git -C "$rwork" push -q origin main

# `pr:`, `agent:`, a finding id and a pass line's range are file text: `review`
# prints each with bidi and C1 controls as `?` (issue #1041). Byte escapes:
# `\u202e` writes literal text in a POSIX locale.
rb=$'\342\200\256\302\233'
rb_clean() { # <case> <output>
  refute "$1: no bidi override" $'\342\200\256' "$2"
  refute "$1: no C1 control" $'\302\233' "$2"
}
git -C "$rwork" checkout -qb rv-bidi main
write_ws bidi.md in-progress "7${rb}" "agent: opus${rb}" ""
commit_all "$rwork" "hostile pr and agent, no findings"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "review: the tier prints, controls as ?" "bidi.md [opus?? " "$out"
expect "review: the verifier line's tier too" "verifier.md at opus??" "$out"
expect "review: the pr edge with no record" \
  "NO findings recorded under ## Review, and this is the edge (pr 7??)" "$out"
rb_clean "review, no record" "$out"
write_ws bidi.md in-progress "7${rb}" "agent: opus${rb}" '- r1: x (no change)'
commit_all "$rwork" "an untagged finding"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "review: the pr edge with no verifier tag" \
  "none of them tagged (verifier), and this is the edge (pr 7??)" "$out"
rb_clean "review, untagged" "$out"
write_ws bidi.md in-progress none "agent: sonnet" \
  "- r2: (verifier) pass over aaaa${rb}..bbbb: 0 findings (no change)" \
  "- r3${rb}: (verifier) y (fixed)"
commit_all "$rwork" "a hostile range and id"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "review: the owed id and range print, controls as ?" \
  "verifier re-pass owed: r3?? fixed since the pass over aaaa??..bbbb;" "$out"
rb_clean "review, re-pass" "$out"
# A lone C1 byte is a terminal control; the same byte inside a letter is not
# (issue #1050).
write_ws bidi.md in-progress none $'agent: op\23331m' ""
commit_all "$rwork" "a lone C1 byte in the tier"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "review: a lone C1 byte prints as ?" "bidi.md [op?31m " "$out"
refute "review: no lone C1 byte" $'\233' "$out"
write_ws bidi.md in-progress none "agent: é—€Û" ""
commit_all "$rwork" "letters whose bytes are in the C1 range"
out="$(JOHARNESS_REVIEW=on jr review)"
expect "review: valid UTF-8 prints unchanged" "bidi.md [é—€Û " "$out"
git -C "$rwork" checkout -q main

# A dangling symlink workstream file is read as empty: no shell error names it
# raw (issue #1056).
_vc=$'\302\233'
git -C "$rwork" checkout -qb dangling main
mkdir -p "${rwork}/docs/handover"
if ln -s /nonexistent "${rwork}/docs/handover/x${_vc}y.md" 2>/dev/null; then
  commit_all "$rwork" "a dangling workstream file"
  out="$(JOHARNESS_REVIEW=on jr ci -v | sed -n '/== review/,/^$/p')"
  expect "review names the dangling file escaped" "docs/handover/x?y.md [" "$out"
  refute "review: dangling file, no raw C1 bytes" "$_vc" "$out"
  refute "review: dangling file, no shell open error" "No such file" "$out"
else
  skip "a dangling workstream file prints no raw name" "no symlinks here"
fi
git -C "$rwork" checkout -q main
