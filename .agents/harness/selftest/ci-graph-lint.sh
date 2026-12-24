# joharness.sh ci: graph lint — one selftest topic, sourced by ../selftest.sh in the
# order that file lists.
#
# Not runnable alone and not meant to be: the runner defines the
# assertion helpers, the counters and the shared fixtures, and sourcing
# is inlining — a topic that builds state a later topic reads behaves
# exactly as it did when they shared one file.
# shellcheck shell=bash
# shellcheck disable=SC2016  # fixtures hold literal backticks

step "joharness.sh ci: graph lint"

lwork="${TMP}/lintwork"
mkdir -p "${lwork}/.agents/harness" "${lwork}/.agents/env/none" \
  "${lwork}/docs/plans" "${lwork}/docs/handover" "${lwork}/docs/product"
cp "${ROOT}/joharness.sh" "${lwork}/joharness.sh"
# The four implemented node types, as a synced consumer carries them
# (.agents/docs is in the sync engine's DIRS). Without these the fixture is a
# tree whose types are all undefined, and the unknown-type check below warns
# on every one — which the suite would not have caught, because it greps
# lint_section for specific edge strings. It surfaced in the SHALLOW clone
# further down: git does not track an empty directory, so a `mkdir -p` here
# is invisible there and the clone warned three times.
for _t in plans research product handover; do
  mkdir -p "${lwork}/.agents/docs/${_t}"
  printf '# %s\n' "$_t" >"${lwork}/.agents/docs/${_t}/README.md"
done
printf '#!/usr/bin/env bash\nprintf "1 passed, 0 failed\\n"\nexit 0\n' >"${lwork}/.agents/harness/selftest.sh"
chmod +x "${lwork}/.agents/harness/selftest.sh" "${lwork}/joharness.sh"
git init -q "$lwork"
git -C "$lwork" symbolic-ref HEAD refs/heads/main
commit_all "$lwork" "scratch harness"

# One full ci run per fixture state: output and exit code from the same
# invocation, so no state pays shellcheck twice.
lint_ci() { CLAUDE_PROJECT_DIR="$lwork" JOHARNESS_CONF="${lwork}/joharness.conf" \
  GITHUB_ACTIONS='' "${lwork}/joharness.sh" ci 2>&1; }
lint_section() { sed -n '/== graph lint/,/^$/p' <<<"$1"; }

full="$(lint_ci)"
out="$(lint_section "$full")"
expect "empty queue reads sound" "edges sound (0 plans, 0 research, 0 workstreams, 0 requirements)" "$out"

# Research nodes and the `research:` edge. Same three-way answer `needs`
# gets, because it is the same question about a different directory — and
# the failure direction is the dangerous one: a typo here reads as "nothing
# blocks this plan", which is a plan running on an unsettled question.
mkdir -p "${lwork}/docs/research"
cat >"${lwork}/docs/plans/waits-on-nothing.md" <<'EOF'
---
plan: waits-on-nothing
urgency: normal
agent: sonnet
effort: high
research: no-such-question
---
EOF
commit_all "$lwork" "plan naming a question that never existed"
out="$(lint_section "$(lint_ci)")"
expect "a research edge to nothing is red" \
  "research 'no-such-question' — no such question, never existed" "$out"
expect "the red says what the typo costs" "Plan reads as unblocked" "$out"

cat >"${lwork}/docs/research/no-such-question.md" <<'EOF'
---
research: no-such-question
urgency: normal
agent: opus
effort: high
graduates: joharness.sh
---
EOF
commit_all "$lwork" "the question exists now"
out="$(lint_section "$(lint_ci)")"
# NO-REGRESSION, labelled: "no such question" is a string only this diff can
# print, so this refute passes with joharness.sh reverted too. It guards the
# resolving case against a future edit, it does not prove the current one.
refute "a resolving research edge is not red" "no such question" "$out"
expect "research nodes are counted in the summary" "1 research," "$out"

# graduates: is the one edge only this node type carries, and the whole
# reason the node exists is that the answer outlives the session.
#
# The DIRECTORY is the gate, not the file. The README tells a graduating
# session to write a new why-explanation, so requiring the target to exist
# already reds exactly the questions this node is for — while a wrong
# directory is still the typo that loses the answer.
cat >"${lwork}/docs/research/nowhere-to-land.md" <<'EOF'
---
research: nowhere-to-land
urgency: normal
agent: opus
effort: high
graduates: docs/does-not-exist.md
---
EOF
commit_all "$lwork" "question graduating into a file the PR will write"
out="$(lint_section "$(lint_ci)")"
expect "a target the graduating PR will create is a warning" \
  "graduates 'docs/does-not-exist.md' — not in the tree yet" "$out"
refute "and not a red" \
  "DEAD docs/research/nowhere-to-land.md: graduates" "$out"

cat >"${lwork}/docs/research/nowhere-to-land.md" <<'EOF'
---
research: nowhere-to-land
urgency: normal
agent: opus
effort: high
graduates: docs/no-such-dir/answer.md
---
EOF
commit_all "$lwork" "question graduating into a directory that is not there"
out="$(lint_section "$(lint_ci)")"
expect "a target directory that is not in the tree is red" \
  "graduates 'docs/no-such-dir/answer.md' — its directory is not in this tree" "$out"

# A root-level target is legitimate — a question about the entrypoint
# graduates into the entrypoint — and the first version of the directory
# check reded it, because stripping the last path segment off a name with no
# slash leaves the name.
cat >"${lwork}/docs/research/nowhere-to-land.md" <<'EOF'
---
research: nowhere-to-land
urgency: normal
agent: opus
effort: high
graduates: joharness.sh
---
EOF
commit_all "$lwork" "question graduating into a root-level file"
out="$(lint_section "$(lint_ci)")"
refute "a root-level graduation target is not red" \
  "graduates 'joharness.sh'" "$out"

cat >"${lwork}/docs/research/nowhere-to-land.md" <<'EOF'
---
research: nowhere-to-land
urgency: normal
agent: opus
effort: high
---
EOF
commit_all "$lwork" "question with no graduates at all"
out="$(lint_section "$(lint_ci)")"
expect "no graduates at all is red" "no graduates:" "$out"
expect "the red says why that matters" "does not survive the session" "$out"

# Vocabulary, the same three fields a plan is held to.
cat >"${lwork}/docs/research/nowhere-to-land.md" <<'EOF'
---
research: nowhere-to-land
urgency: normal
agent: gpt
effort: high
graduates: joharness.sh
---
EOF
commit_all "$lwork" "question on a tier that does not exist"
out="$(lint_section "$(lint_ci)")"
expect "a research file's agent tier is vocabulary-checked" \
  "agent 'gpt' not one of: haiku sonnet opus fable" "$out"

# A plain document in docs/research is NOT a node. docs/research is the one
# queue dir that also holds prose a session wrote — reference material, not
# a scheduled question — and a consumer synced before the research-node
# protocol carries such files with no frontmatter at all. Reding them turns
# a green consumer red over files it never meant as nodes (measured in one:
# 13 documents, 65 DEAD, ci pass -> FAIL, measured both ways). A file whose
# first line is NOT `---` is a document: not linted, not scheduled.
#
# Fixed here so a well-formed question still linting is what makes the pass
# meaningful: nowhere-to-land above stays a node and its `graduates` red
# still fires; only the prose is exempt.
cat >"${lwork}/docs/research/PLAIN-NOTES.md" <<'EOF'
# Three Postgres technologies, priced against the CRM

**Status:** research input — findings taken, ADR 0085 turned them into
decisions. No frontmatter: this is a document, not a queue node.
EOF
commit_all "$lwork" "a plain document with no frontmatter"
out="$(lint_section "$(lint_ci)")"
refute "a frontmatter-less document is not reded as a node" \
  "PLAIN-NOTES" "$out"

# THE ESCAPE HATCH the plan flagged (research-nodes-red-a-clean-consumer):
# frontmatter-presence must not let a real node dodge the gate by dropping
# ONE key. A node that KEEPS its `---` block and forgets `graduates` is
# still DEAD — the exemption is for prose with no block at all, never for a
# node shedding a field. This is the case that fails if the filter is drawn
# at "any missing key" instead of "no frontmatter block".
cat >"${lwork}/docs/research/half-a-node.md" <<'EOF'
---
research: half-a-node
urgency: normal
agent: opus
effort: high
---
EOF
commit_all "$lwork" "a node with a block but no graduates"
out="$(lint_section "$(lint_ci)")"
expect "a node that keeps its block but forgets a key is still DEAD" \
  "DEAD docs/research/half-a-node.md: no graduates:" "$out"
git -C "$lwork" rm -q docs/research/PLAIN-NOTES.md docs/research/half-a-node.md
commit_all "$lwork" "drop the plain-document cases"

# A question is queue work a session PICKS, so a session settling one has to
# be able to record the claim. The workstream file's `plan:` is the only
# claim edge the hook reads, so it carries both — before this, `plan:
# <question>` was DEAD and reded ci, and `plan: none` left the question
# listing as free for a second session to pick up. That is #119's duplicate
# claim, rebuilt for the new node type.
cat >"${lwork}/docs/handover/settling-a-question.md" <<'EOF'
---
workstream: settling-a-question
status: in-progress
agent: opus
plan: no-such-question
---

## Goal
Fixture.
EOF
commit_all "$lwork" "a workstream claiming a question"
out="$(lint_section "$(lint_ci)")"
refute "claiming a question is not a dead edge" \
  "settling-a-question" "$out"

fixture_rm "$lwork" "drop the claim fixture" docs/handover/settling-a-question.md

fixture_rm "$lwork" "back to a clean fixture" \
  docs/research/nowhere-to-land.md docs/research/no-such-question.md \
  docs/plans/waits-on-nothing.md

# The issue claim's validator (#119). Untested until now — deleting the whole
# case block from lint_graph left the suite at 728 passed, which is the
# "green both ways = pins nothing" the Loop warns about. It matters because
# the hook DROPS what it cannot parse, and a dropped claim reads as "this
# issue is free": the failure the field exists to prevent.
cat >"${lwork}/docs/handover/claim-ok.md" <<'EOF'
---
workstream: claim-ok
status: in-progress
issue: #114
---

## Goal
Fixture.
EOF
cat >"${lwork}/docs/handover/claim-bad.md" <<'EOF'
---
workstream: claim-bad
status: in-progress
issue: fourteen
---

## Goal
Fixture.
EOF
cat >"${lwork}/docs/handover/claim-padded.md" <<'EOF'
---
workstream: claim-padded
status: in-progress
issue: 0114
---

## Goal
Fixture.
EOF
cat >"${lwork}/docs/handover/claim-list.md" <<'EOF'
---
workstream: claim-list
status: in-progress
issue: 12, 13
---

## Goal
Fixture.
EOF
cat >"${lwork}/docs/handover/claim-none.md" <<'EOF'
---
workstream: claim-none
status: in-progress
issue: none
---

## Goal
Fixture.
EOF
full="$(lint_ci)"
out="$(lint_section "$full")"
expect "a word is not an issue number" \
  "claim-bad.md: issue 'fourteen' — not a number" "$out"
# Padded renders fine and still gets duplicated: a reader scanning for #114
# does not match #0114. The severe direction wearing the harmless one's face.
expect "a padded number is red, with the reason" \
  "leading zero" "$out"
refute "a hash-prefixed number is fine" "claim-ok.md: issue" "$out"
refute "and so is none" "claim-none.md: issue" "$out"
# A plan's issue: takes a list (one defect filed twice); a claim stays one.
expect "a workstream claim's issue: stays one number" \
  "claim-list.md: issue '12, 13' — not a number" "$out"
rm -f "${lwork}/docs/handover/claim-bad.md" "${lwork}/docs/handover/claim-padded.md" \
  "${lwork}/docs/handover/claim-list.md"
out="$(lint_section "$(lint_ci)")"
refute "clearing them clears the lint" "not a number" "$out"
rm -f "${lwork}/docs/handover/claim-ok.md" "${lwork}/docs/handover/claim-none.md"

# A planning manager claims a REQUIREMENT by its stem (`/manager`, item kinds).
# Before, `plan: <requirement>` reded here as a claim on nothing, so the
# manager obeying its own instructions failed ci.
printf -- '---\nrequirement: claim-goal\npriority: normal\n---\n\n## Goal\nFixture.\n' \
  >"${lwork}/docs/product/claim-goal.md"
printf -- '---\nworkstream: plan-goal\nstatus: in-progress\nplan: claim-goal\n---\n\n## Goal\nFixture.\n' \
  >"${lwork}/docs/handover/plan-goal.md"
out="$(lint_section "$(lint_ci)")"
refute "a claim naming a requirement is not dead" "plan 'claim-goal'" "$out"
rm -f "${lwork}/docs/product/claim-goal.md" "${lwork}/docs/handover/plan-goal.md"

# A requirement's `needs:` resolves as a plan's does, against plans, questions
# and requirements; `hold:` is any text.
printf -- '---\nplan: np\nurgency: normal\nagent: sonnet\neffort: high\nrequirement: planned-hold\n---\n\n## Goal\nFixture.\n' \
  >"${lwork}/docs/plans/np.md"
printf -- '---\nrequirement: nr-bad\npriority: normal\nneeds: nosuch\n---\n' >"${lwork}/docs/product/nr-bad.md"
printf -- '---\nrequirement: nr-self\npriority: normal\nneeds: nr-self\n---\n' >"${lwork}/docs/product/nr-self.md"
printf -- '---\nrequirement: nr-ok\npriority: normal\nneeds: np\nhold: any words here\n---\n' >"${lwork}/docs/product/nr-ok.md"
printf -- '---\nrequirement: planned-hold\npriority: normal\nhold: paused\n---\n' >"${lwork}/docs/product/planned-hold.md"
out="$(lint_section "$(lint_ci)")"
expect "a requirement needing nothing real is red" \
  "nr-bad.md: needs 'nosuch' — no such plan, question or requirement" "$out"
expect "a requirement needing itself is red" \
  "nr-self.md: needs 'nr-self' — names itself" "$out"
refute "a requirement needing an open plan is fine" "nr-ok.md: needs" "$out"
refute "and a hold with any words" "nr-ok.md: hold" "$out"
expect "a held requirement an open plan names warns" \
  "planned-hold.md: held, but planned" "$out"
refute "an unplanned hold does not" "nr-ok.md: held, but planned" "$out"
rm -f "${lwork}/docs/plans/np.md" "${lwork}/docs/product/nr-bad.md" \
  "${lwork}/docs/product/nr-self.md" "${lwork}/docs/product/nr-ok.md" \
  "${lwork}/docs/product/planned-hold.md"

# Never-existed names and a bad enum: hard facts, red, ci fails.
cat >"${lwork}/docs/plans/bad.md" <<'EOF'
---
plan: bad
urgency: normal
agent: gpt5
effort: low medium
needs: never-was
---

## Goal
Fixture.
EOF
printf -- '---\nrequirement: needs-gone\npriority: normal\nneeds: dep, gone-req\n---\n' \
  >"${lwork}/docs/product/needs-gone.md"
printf 'live_symbol() { :; }\n' >"${lwork}/probe.sh"
# shellcheck disable=SC2016  # backticks are the fixture's text
printf 'Prose ref `probe.sh:stale_doc_sym` and `probe.sh:live_symbol`.\n' \
  >"${lwork}/.agents/docs/plans.md"
cat >"${lwork}/docs/handover/lost-ws.md" <<'EOF'
---
workstream: lost-ws
status: in-progress
plan: never-was-plan
---

## Goal
Fixture.
EOF
full="$(lint_ci)"; rc=$?
out="$(lint_section "$full")"
expect "enum outside vocabulary is red" \
  "agent 'gpt5' not one of: haiku sonnet opus fable" "$out"
expect "adjacent vocabulary words are not a value" \
  "effort 'low medium' not one of" "$out"
expect "dangling needs is red" \
  "needs 'never-was' — no such plan or requirement, never existed" "$out"
expect "dangling claim is red" \
  "plan 'never-was-plan' — no such plan, question or requirement, never existed" "$out"
if [ "$rc" -ne 0 ]; then
  pass "dead edges fail ci"
else
  fail "dead edges fail ci"
fi

# Delete-on-merge history: a needed plan deleted from the tree is done
# work — silent by design. A claim or a served requirement pointing at
# history is odd enough to warn, never red. Anchors warn only.
printf 'dep plan\n' >"${lwork}/docs/plans/dep.md"
printf 'req\n' >"${lwork}/docs/product/gone-req.md"
commit_all "$lwork" "add dep and req"
git -C "$lwork" rm -q docs/plans/dep.md docs/product/gone-req.md
commit_all "$lwork" "merge deletes dep and req"
cat >"${lwork}/docs/plans/bad.md" <<'EOF'
---
plan: good
urgency: normal
agent: sonnet
effort: high
needs: dep
requirement: gone-req
---

## Goal
Fixture.
EOF
cat >"${lwork}/docs/handover/lost-ws.md" <<'EOF'
---
workstream: lost-ws
status: review
plan: dep
---

## Goal
Fixture.

## Where to look
- `missing/file.sh:symbol` — anchor probe.
- `probe.sh:gone_symbol` — symbol absent from an existing file.
- `probe.sh:live_symbol` — symbol present, never warned.
- `probe.sh:12` — a line number.
- `https://k3d.io` — a URL is not a path, never warned.
- `SOME_KNOB_LIMIT=0` — a knob is not a path, never warned.
- `SOME_ENV_TOGGLE` — no slash, no dot: not this lint's business.
EOF
full="$(lint_ci)"; rc=$?
out="$(lint_section "$full")"
refute "needs on a merged plan is silent" "DEAD" "$out"
expect "claim on a merged plan warns" \
  "claims plan 'dep' gone from tree" "$out"
expect "serving a vanished requirement warns" \
  "requirement 'gone-req' gone from tree" "$out"
refute "a requirement needing items that existed and are gone is fine" \
  "needs-gone.md: needs" "$out"
rm -f "${lwork}/docs/product/needs-gone.md"
expect "stale anchor warns" \
  "anchor 'missing/file.sh' not in tree" "$out"
expect "stale symbol warns" \
  "anchor 'probe.sh:gone_symbol' — symbol not in file" "$out"
refute "live symbol is not warned" "probe.sh:live_symbol' — symbol" "$out"
expect "line-number anchor warns" \
  "anchor 'probe.sh:12' is a line number" "$out"
expect "stale doc ref warns" \
  "ref 'probe.sh:stale_doc_sym' — symbol not in file" "$out"
refute "live doc ref is not warned" "ref 'probe.sh:live_symbol'" "$out"
rm -f "${lwork}/.agents/docs/plans.md"
printf '# plans\n' >"${lwork}/.agents/docs/plans.md"
refute "URL anchor is not warned" "anchor 'https'" "$out"
refute "knob anchor is not warned" "anchor 'SOME_KNOB_LIMIT" "$out"
refute "bare-word anchor is not warned" "anchor 'SOME_ENV_TOGGLE'" "$out"
if [ "$rc" -eq 0 ]; then
  pass "warnings keep ci green"
else
  fail "warnings keep ci green"
fi

# Instances of a node type that does not exist yet. lint_graph checks EDGES
# between nodes and had nothing to say about a whole DIRECTORY of them whose
# type the harness does not implement — which is how four research files sat
# on main for days with no shape, no listing and no lint.
#
# The fixture needs .agents/docs/ to exist at all, because the check declines
# without it (a tree missing the harness's own docs has a sync problem, not
# an early node type, and the check cannot tell those apart).
#
# Targeted `git add`, never `add -A`: the block above leaves `bad.md` edited
# in the WORKING TREE on purpose, and the shallow case below reads the
# clone's HEAD, where it must still say `needs: never-was`. An `add -A` here
# committed that edit and the shallow case started asserting against a
# fixture nobody meant to change. Second time this session.
mkdir -p "${lwork}/docs/decisions"
cat >"${lwork}/docs/decisions/pick-a-database.md" <<'EOF'
---
decision: pick-a-database
urgency: normal
---

## Question
Fixture.
EOF
cat >"${lwork}/docs/decisions/pick-a-queue.md" <<'EOF'
---
decision: pick-a-queue
urgency: normal
---

## Question
Fixture.
EOF
git -C "$lwork" add docs/decisions
git -C "$lwork" commit -qm "two nodes of a type nothing implements"
full="$(lint_ci)"; rc=$?
out="$(lint_section "$full")"
expect "an unimplemented node type is named" "docs/decisions/" "$out"
# The other half, and the one the suite missed: types this fixture DOES
# implement must stay quiet while an unimplemented one is being reported.
refute "an implemented type is not swept up with it" "docs/plans/:" "$out"
expect "the warning counts the instances" "2 file(s)" "$out"
expect "the warning names the field they use" "'decision:' field" "$out"
expect "the warning says what is missing" "no .agents/docs/decisions/" "$out"
# Half of a pair: a tree with no such check is green here too. What makes
# this evidence is the four expects above, which fail there — together they
# say the warning fired AND stayed a warning.
if [ "$rc" -eq 0 ]; then
  pass "an unimplemented node type is a warning, not a red"
else
  fail "an unimplemented node type is a warning, not a red (got ${rc})"
fi

# Implementing the type silences it. This is the acceptance the plan names,
# and the half that makes the warning actionable rather than permanent.
mkdir -p "${lwork}/.agents/docs/decisions"
printf '# Decisions\n' >"${lwork}/.agents/docs/decisions/README.md"
git -C "$lwork" add .agents/docs/decisions
git -C "$lwork" commit -qm "the type exists now"
out="$(lint_section "$(lint_ci)")"
# NO-REGRESSION, labelled: a lint that never warns never warns here either.
# It pins that the warning is ACTIONABLE — that doing the thing it asks for
# ends it — which is the difference between a finding and a permanent
# fixture of the output.
refute "implementing the type silences the warning" "docs/decisions/" "$out"

# Prose is not a node. A consumer keeping ordinary documentation under docs/
# must not be told it has an undefined node type — a false warning trains
# sessions to ignore the channel the real findings ride on, which is why the
# signal is self-naming frontmatter and not frontmatter at all.
mkdir -p "${lwork}/docs/notes"
cat >"${lwork}/docs/notes/how-we-deploy.md" <<'EOF'
---
title: How we deploy
author: someone
---

Prose, with frontmatter, and not a node.
EOF
printf 'No frontmatter at all.\n' >"${lwork}/docs/notes/scratch.md"
git -C "$lwork" add docs/notes
git -C "$lwork" commit -qm "ordinary documentation under docs/"
out="$(lint_section "$(lint_ci)")"
# NO-REGRESSION as well, and the one worth keeping anyway: it is the guard
# against the cheaper signal ("has frontmatter") somebody will reach for the
# next time this code is touched.
refute "prose with frontmatter is not an undefined node type" "docs/notes/" "$out"

# A file whose first field names something OTHER than itself is not naming
# itself, and the count must not include it — the discriminator is the
# equality, not the presence of a key.
mkdir -p "${lwork}/docs/mixed"
cat >"${lwork}/docs/mixed/real-node.md" <<'EOF'
---
mixed: real-node
---
EOF
cat >"${lwork}/docs/mixed/not-a-node.md" <<'EOF'
---
mixed: something-else-entirely
---
EOF
git -C "$lwork" add docs/mixed
git -C "$lwork" commit -qm "one self-naming file beside one that is not"
out="$(lint_section "$(lint_ci)")"
expect "only self-naming files are counted" "docs/mixed/: 1 file(s)" "$out"

# Through git, not rm -rf: `.agents/docs/decisions/README.md` is TRACKED
# here, and removing it from disk alone leaves the fixture with an
# uncommitted deletion that later states inherit. fixture_rm exists for this
# (PR 125 r19) and using rm here was the same lesson unlearned two hundred
# lines later.
fixture_rm "$lwork" "clear the node-type fixtures" \
  docs/decisions/pick-a-database.md docs/decisions/pick-a-queue.md \
  docs/notes/how-we-deploy.md docs/notes/scratch.md \
  docs/mixed/real-node.md docs/mixed/not-a-node.md \
  .agents/docs/decisions/README.md
rmdir "${lwork}/docs/decisions" "${lwork}/docs/notes" "${lwork}/docs/mixed" \
  "${lwork}/.agents/docs/decisions" 2>/dev/null || :

# The guard that makes all of the above answerable: no .agents/docs at all,
# no verdict. Untested until now, and removing the guard left the suite green
# — while a tree missing the harness docs is a sync problem, not an early
# node type, and warning there is a guess dressed as a finding.
mv "${lwork}/.agents/docs" "${lwork}/.agents/docs-hidden"
out="$(lint_section "$(lint_ci)")"
refute "no harness docs at all means no verdict" "name themselves" "$out"
mv "${lwork}/.agents/docs-hidden" "${lwork}/.agents/docs"

# A shallow checkout cannot tell a typo from a merged-and-deleted plan:
# the never-existed red must degrade to a warning there, or ci would be
# green locally and red on a depth-1 runner — the invariant broken in the
# bad direction. The clone's HEAD carries the red-case fixtures committed
# above; only history is missing.
# The research edge takes the same three-way answer, so it needs the same
# case: without one, a consumer's depth-1 CI could red on a merged-and-
# deleted question and no local run would ever show it.
cat >"${lwork}/docs/plans/waits-shallow.md" <<'EOF'
---
plan: waits-shallow
urgency: normal
agent: sonnet
effort: high
research: never-asked
---
EOF
# This ONE file, not `add -A`. The case below reads the clone's HEAD, and the
# state it needs is one the block above left UNCOMMITTED on purpose: `bad.md`
# carries `needs: never-was` in HEAD and `needs: dep` only in the working
# tree. A `commit_all` here swept that working-tree edit into HEAD and the
# neighbour started asserting against a fixture nobody meant to change.
git -C "$lwork" add docs/plans/waits-shallow.md
git -C "$lwork" commit -qm "plan waiting on a question with no history here"

lshallow="${TMP}/lintshallow"
if git clone -q --depth 1 "file://${lwork}" "$lshallow" 2>/dev/null; then
  out="$(CLAUDE_PROJECT_DIR="$lshallow" JOHARNESS_CONF="${lshallow}/joharness.conf" \
    GITHUB_ACTIONS='' "${lshallow}/joharness.sh" ci 2>&1 |
    sed -n '/== graph lint/,/^$/p')"
  expect "shallow history degrades dangling needs to a warning" \
    "needs 'never-was' unknown here (shallow history)" "$out"
  refute "shallow history does not claim never existed" \
    "needs 'never-was' — no such plan" "$out"
  expect "shallow history degrades a dangling research edge too" \
    "research 'never-asked' unknown here (shallow history)" "$out"
  refute "shallow history does not call a question a typo" \
    "research 'never-asked' — no such question" "$out"
else
  skip "shallow-history lint degrade" "file:// shallow clone unavailable here"
fi

# --- a node with no frontmatter at all --------------------------------------
# lint_enum returns 0 on an EMPTY value — right for an optional field, wrong
# for one the queue schedules on — so a node carrying no frontmatter passed
# every check in silence. It cost a whole plan: an edit merged in PR 140
# rebuilt a plan file from its `## Goal` heading onward and took the
# frontmatter with it, `ci` stayed green, and the queue then listed the plan
# unscoped with a defaulted tier. Nothing red anywhere said so.
printf '## Goal\n\nA plan whose frontmatter went missing.\n' \
  >"${lwork}/docs/plans/no-frontmatter.md"
git -C "$lwork" add docs/plans/no-frontmatter.md
git -C "$lwork" commit -qm "a plan with no frontmatter"
out="$(lint_section "$(lint_ci)")"
expect "a plan with no frontmatter is red on its plan key" \
  "no-frontmatter.md: no plan:" "$out"
expect "and on its tier, which is what the queue schedules on" \
  "no-frontmatter.md: no agent:" "$out"
expect "and on effort" "no-frontmatter.md: no effort:" "$out"
expect "and the message says why an absent key is not a default" \
  "reads as a default rather than as a mistake" "$out"

# One key missing, the rest present: the check has to be per key, not a single
# "has frontmatter" test, or a node that loses only its tier stays green.
printf -- '---\nplan: tierless\nurgency: normal\neffort: medium\n---\n\n## Goal\nx\n' \
  >"${lwork}/docs/plans/tierless.md"
git -C "$lwork" rm -q docs/plans/no-frontmatter.md
git -C "$lwork" add docs/plans/tierless.md
git -C "$lwork" commit -qm "a plan missing only its tier"
out="$(lint_section "$(lint_ci)")"
expect "a plan missing only its tier is still red" "tierless.md: no agent:" "$out"
refute "and is not reported for the keys it has" "tierless.md: no effort:" "$out"

# scope stays OPTIONAL. The hook already reports an unscoped plan and says what
# to do; making it red here would turn a by-design warning into a gate.
refute "an absent scope is not red" "tierless.md: no scope:" "$out"

# The same gap one node type over. A research file the queue lists is
# scheduled on the same three fields.
git -C "$lwork" rm -q docs/plans/tierless.md
mkdir -p "${lwork}/docs/research"
printf -- '---\nresearch: tierless-q\nurgency: normal\neffort: high\ngraduates: .agents/docs/plans.md\n---\n\n## Question\nx\n' \
  >"${lwork}/docs/research/tierless-q.md"
git -C "$lwork" add docs/research/tierless-q.md
git -C "$lwork" commit -qm "a research node missing only its tier"
out="$(lint_section "$(lint_ci)")"
expect "a research node missing its tier is red too" \
  "tierless-q.md: no agent:" "$out"
git -C "$lwork" rm -q docs/research/tierless-q.md
git -C "$lwork" commit -qm "clear the fixture"

# --- routing decides nodehood ------------------------------------------------
# A consumer's own documents lived under docs/research/ before the protocol
# existed, and reding five keys per file is how a sync turned a green
# consumer red (docs/plans/research-nodes-red-a-clean-consumer.md measured
# 13 files x 5 keys against a consumer at 847f64e). Routing is the fix: a file
# there is a node when it carries a `research:` key or an open plan's
# `research:` edge names its stem — and NOTHING else is.
#
# The earlier states deliberately leave red and warned fixtures in the
# tree; the first case below needs the clean-pass summary, which prints
# only when nothing is red or warned. -f because bad.md carries a
# working-tree edit an earlier case left on purpose.
git -C "$lwork" rm -qf docs/plans/bad.md docs/plans/waits-shallow.md \
  docs/handover/lost-ws.md
git -C "$lwork" commit -qm "clear the red fixtures"
# Removing a directory's last file removes the directory — the same trap
# fixture_rm restores after, restored here by hand for the same reason.
mkdir -p "${lwork}/docs/plans" "${lwork}/docs/handover"

mkdir -p "${lwork}/docs/research"
printf '# Postgres stack\n\nAnswered history; a domain document.\n' \
  >"${lwork}/docs/research/POSTGRES-STACK-2026.md"
cat >"${lwork}/docs/research/adr-notes.md" <<'EOF'
---
title: ADR notes
author: someone
---

Prose with unrelated frontmatter — intent to be a document, not a node.
EOF
git -C "$lwork" add docs/research
git -C "$lwork" commit -qm "two consumer documents that predate the protocol"
full="$(lint_ci)"; rc=$?
out="$(lint_section "$full")"
refute "a consumer document is not linted for node keys" \
  "DEAD docs/research/POSTGRES-STACK-2026.md" "$out"
refute "unrelated frontmatter is not node intent" \
  "DEAD docs/research/adr-notes.md" "$out"
expect "the skip is counted, not silent" \
  "2 document(s) under docs/research/" "$out"
if [ "$rc" -eq 0 ]; then
  pass "a tree of consumer documents lints green"
else
  fail "a tree of consumer documents lints green (got ${rc})"
fi

# The referenced half of the escape hatch: a node a plan waits on cannot
# leave the queue by dropping its frontmatter, because the plan's edge
# alone makes it a node and its missing keys red.
#
# NO-REGRESSION, labelled: the two expects below pass on the pre-routing
# tree too, where EVERY file here was a node. The evidence is the pair —
# the refute after them reds there, and together they say the reds come
# from the reference, not from the directory.
cat >"${lwork}/docs/plans/waits-routing.md" <<'EOF'
---
plan: waits-routing
urgency: normal
agent: sonnet
effort: high
research: POSTGRES-STACK-2026
---
EOF
git -C "$lwork" add docs/plans/waits-routing.md
git -C "$lwork" commit -qm "a plan routes to the frontmatterless file"
out="$(lint_section "$(lint_ci)")"
expect "a plan's edge makes the file a node" \
  "POSTGRES-STACK-2026.md: no research:" "$out"
expect "and reds the tier the queue would schedule on" \
  "POSTGRES-STACK-2026.md: no agent:" "$out"
fixture_rm "$lwork" "the plan is gone again" docs/plans/waits-routing.md
out="$(lint_section "$(lint_ci)")"
# Second half of the pair: same file, reference withdrawn, document again.
refute "unreferenced again reads as a document again" \
  "POSTGRES-STACK-2026.md: no research:" "$out"

# A `research:` key that names a DIFFERENT file is a typo, never a
# document — a mis-named node skipped as prose would leave the queue
# wearing a document's face.
cat >"${lwork}/docs/research/mis-named.md" <<'EOF'
---
research: some-other-name
urgency: normal
agent: opus
effort: high
graduates: joharness.sh
---
EOF
git -C "$lwork" add docs/research/mis-named.md
git -C "$lwork" commit -qm "a node naming something other than itself"
out="$(lint_section "$(lint_ci)")"
expect "a mis-named node is red, not a document" \
  "mis-named.md: research 'some-other-name' — does not name this file" "$out"
fixture_rm "$lwork" "drop the mis-named node" docs/research/mis-named.md

# The unreferenced half: history convicts. A file whose own line once
# carried its self-name and no longer does was a node — the PR 140 shape
# (a file rebuilt from its first heading onward), which before this check
# silently left the queue.
cat >"${lwork}/docs/research/decayed-q.md" <<'EOF'
---
research: decayed-q
urgency: normal
agent: opus
effort: high
graduates: joharness.sh
---

## Question
x
EOF
git -C "$lwork" add docs/research/decayed-q.md
git -C "$lwork" commit -qm "a real node, committed"
printf '## Question\n\nrebuilt from the heading onward\n' \
  >"${lwork}/docs/research/decayed-q.md"
out="$(lint_section "$(lint_ci)")"
expect "an uncommitted frontmatter drop is a decayed node" \
  "decayed-q.md: was a node" "$out"
git -C "$lwork" add docs/research/decayed-q.md
git -C "$lwork" commit -qm "the drop is committed"
out="$(lint_section "$(lint_ci)")"
expect "a committed frontmatter drop is a decayed node" \
  "decayed-q.md: was a node" "$out"
expect "and the red names the remedy" \
  "Restore the frontmatter or delete the file" "$out"
# Both remedies close it: restore first, then delete. NO-REGRESSION,
# labelled: a tree with no decay check never prints "was a node" either;
# what these pin is that the red is ACTIONABLE — doing what it asks ends
# it — beside the two expects above, which red without the check.
cat >"${lwork}/docs/research/decayed-q.md" <<'EOF'
---
research: decayed-q
urgency: normal
agent: opus
effort: high
graduates: joharness.sh
---

## Question
x
EOF
git -C "$lwork" add docs/research/decayed-q.md
git -C "$lwork" commit -qm "the frontmatter is restored"
out="$(lint_section "$(lint_ci)")"
refute "restoring the frontmatter closes the decay red" "was a node" "$out"
fixture_rm "$lwork" "the node is deleted instead" docs/research/decayed-q.md
out="$(lint_section "$(lint_ci)")"
refute "deleting the file closes it too" "was a node" "$out"

# Prose mentioning the magic string is not decay: the file still CONTAINS
# its would-be self-name, so history proving the string was ever added
# proves nothing about a dropped block. The guard is the current-content
# check. NO-REGRESSION against the whole diff (a tree with no decay check
# passes trivially); what it pins is the guard inside it — mutate the
# grep away and this is the case that reds.
printf '# Notes\n\nThe old format used a line like research: prose-doc up top.\n' \
  >"${lwork}/docs/research/prose-doc.md"
git -C "$lwork" add docs/research/prose-doc.md
git -C "$lwork" commit -qm "a document whose prose mentions its own stem"
out="$(lint_section "$(lint_ci)")"
refute "prose mentioning the self-name is not a decayed node" \
  "prose-doc.md: was a node" "$out"
fixture_rm "$lwork" "drop the prose document" docs/research/prose-doc.md

# Canonical is the one tree where a plain document here warns: consumers
# keep documents in this directory legitimately, canonical keeps only
# nodes, and routing's silence would otherwise be a new blind spot there.
# Only the lint section is asserted — the flag switches other ci parts
# this fixture does not carry.
printf 'JOHARNESS_CANONICAL=1\n' >"${lwork}/joharness.conf"
out="$(lint_section "$(lint_ci)")"
expect "canonical warns on a stray document" \
  "a document, not a node" "$out"
refute "and it is a warning, not a red" \
  "DEAD docs/research/POSTGRES-STACK-2026.md" "$out"
rm -f "${lwork}/joharness.conf"

# cleanup counts what the base branch already carries — the lint guards
# edges, and what main accreted before this feature never crosses one
# again until touched. A decayed node on the ref for the DECAYED row:
# built and dropped like the case above, then left standing.
cat >"${lwork}/docs/research/rotted-q.md" <<'EOF'
---
research: rotted-q
urgency: normal
agent: opus
effort: high
graduates: joharness.sh
---
EOF
git -C "$lwork" add docs/research/rotted-q.md
git -C "$lwork" commit -qm "a node that will rot"
printf '## Question\n\ngone\n' >"${lwork}/docs/research/rotted-q.md"
git -C "$lwork" add docs/research/rotted-q.md
git -C "$lwork" commit -qm "and rotted"
# A long file that still carries its line is a document: read through a pipe
# into `grep -q`, `git show` dies of SIGPIPE and the line reads as absent.
printf -- '---\nresearch: long-q\n---\n' >"${lwork}/docs/research/long-q.md"
git -C "$lwork" add docs/research/long-q.md
git -C "$lwork" commit -qm "a second node"
{ printf '## Question\nresearch: long-q\n'; printf '%0200000d\n' 0; } \
  >"${lwork}/docs/research/long-q.md"
git -C "$lwork" add docs/research/long-q.md
git -C "$lwork" commit -qm "grown past a pipe buffer, the line kept"
out="$(CLAUDE_PROJECT_DIR="$lwork" JOHARNESS_CONF="${lwork}/joharness.conf" \
  "${lwork}/joharness.sh" cleanup 2>&1)"
expect "cleanup counts a document" \
  "doc      docs/research/POSTGRES-STACK-2026.md" "$out"
expect "cleanup flags a decayed node" \
  "DECAYED  docs/research/rotted-q.md" "$out"
expect "cleanup reads the whole of a long file for its line" \
  "doc      docs/research/long-q.md" "$out"
fixture_rm "$lwork" "drop the long document" docs/research/long-q.md
# NO-REGRESSION, labelled: report-only cleanup never prints REMOVED
# anywhere; this pins that the new section stays counting when the verbs
# around it grow an --apply.
refute "cleanup never stages either" "REMOVED  docs/research" "$out"
fixture_rm "$lwork" "close the rot for the states below" \
  docs/research/rotted-q.md

# --- the edge field parses the same way for every reader ---------------------
# Four readers of `research:` is three chances to disagree, and they did
# (review r4): lint and the queue split `alpha beta` into two stems while
# cmd_graph and cleanup flattened it to one nonexistent `alphabeta`, so
# the graph painted the waiting plan green while the queue showed it
# blocked. gr_edge_stems is the one parser now.
mkdir -p "${lwork}/docs/plans" "${lwork}/docs/research"
cat >"${lwork}/docs/plans/two-edges.md" <<'EOF'
---
plan: two-edges
urgency: normal
agent: sonnet
effort: high
research: alpha beta
---
EOF
printf '# alpha\n\nprose\n' >"${lwork}/docs/research/alpha.md"
printf '# beta\n\nprose\n' >"${lwork}/docs/research/beta.md"
git -C "$lwork" add docs/plans/two-edges.md docs/research
git -C "$lwork" commit -qm "one plan, two whitespace-separated edges"
out="$(lint_section "$(lint_ci)")"
expect "a whitespace-separated edge routes to the first file" \
  "alpha.md: no research:" "$out"
expect "and to the second" "beta.md: no research:" "$out"
fixture_rm "$lwork" "drop the two-edge fixture" \
  docs/plans/two-edges.md docs/research/alpha.md docs/research/beta.md

# The decay guard reads the frontmatter LINE, not a substring (r5). Two
# escapes closed: a key written with no space, and unrelated prose whose
# text contains the would-be self-name as a prefix.
mkdir -p "${lwork}/docs/research"
printf -- '---\nresearch:tight\nurgency: normal\nagent: opus\neffort: high\ngraduates: joharness.sh\n---\n' \
  >"${lwork}/docs/research/tight.md"
git -C "$lwork" add docs/research/tight.md
git -C "$lwork" commit -qm "a node whose key is written without a space"
printf '## Question\n\nrebuilt\n' >"${lwork}/docs/research/tight.md"
git -C "$lwork" add docs/research/tight.md
git -C "$lwork" commit -qm "and it drops the block"
out="$(lint_section "$(lint_ci)")"
expect "an unspaced key still decays into a red" "tight.md: was a node" "$out"
fixture_rm "$lwork" "drop the unspaced node" docs/research/tight.md

mkdir -p "${lwork}/docs/research"
printf -- '---\nresearch: qr\nurgency: normal\nagent: opus\neffort: high\ngraduates: joharness.sh\n---\n' \
  >"${lwork}/docs/research/qr.md"
git -C "$lwork" add docs/research/qr.md
git -C "$lwork" commit -qm "a node named with a short stem"
printf '## Question\n\nsee research: qr-followup for the rest\n' \
  >"${lwork}/docs/research/qr.md"
git -C "$lwork" add docs/research/qr.md
git -C "$lwork" commit -qm "block dropped, prose mentions a longer stem"
out="$(lint_section "$(lint_ci)")"
expect "a longer stem in prose does not mask a real decay" \
  "qr.md: was a node" "$out"
fixture_rm "$lwork" "drop the short-stem node" docs/research/qr.md

# cleanup: `none` is the template's no-edge value, not a reference (r7),
# and VISION.md is not a node for any other reader (r9).
mkdir -p "${lwork}/docs/plans" "${lwork}/docs/research"
cat >"${lwork}/docs/plans/no-edges.md" <<'EOF'
---
plan: no-edges
urgency: normal
agent: sonnet
effort: high
research: none
---
EOF
printf '# none\n\nA document that happens to be named none.\n' \
  >"${lwork}/docs/research/none.md"
printf '# Vision\n\nNot a node for any reader.\n' \
  >"${lwork}/docs/research/VISION.md"
git -C "$lwork" add docs/plans/no-edges.md docs/research
git -C "$lwork" commit -qm "a none edge, a none.md document and a VISION"
out="$(CLAUDE_PROJECT_DIR="$lwork" JOHARNESS_CONF="${lwork}/joharness.conf" \
  "${lwork}/joharness.sh" cleanup 2>&1)"
expect "a document named none is still a document" \
  "doc      docs/research/none.md" "$out"
refute "and VISION.md is not counted at all" "VISION.md" "$out"
before="$(lint_section "$(lint_ci)" | grep -o '[0-9]* requirements')"
mkdir -p "${lwork}/docs/product"
printf '# Brief\n' >"${lwork}/docs/product/SCOUT.md"
git -C "$lwork" add docs/product/SCOUT.md
git -C "$lwork" commit -qm "a scout brief"
out="$(lint_section "$(lint_ci)")"
refute "docs/product/SCOUT.md draws no lint line" "SCOUT.md" "$out"
expect "docs/product/SCOUT.md is not counted as a requirement" "$before" "$out"
fixture_rm "$lwork" "drop the scout brief" docs/product/SCOUT.md
fixture_rm "$lwork" "drop the none fixtures" \
  docs/plans/no-edges.md docs/research/none.md docs/research/VISION.md

# fable is a judgement tier, never a build (.agents/docs/agent-selection.md,
# Lineup): the tier is vocabulary, and a plan naming it must scope only prose.
cat >"${lwork}/docs/plans/fable-docs.md" <<'EOF2'
---
plan: fable-docs
urgency: normal
agent: fable
effort: high
scope: docs/x.md, shared: .agents/docs/y.md, .claude/commands/z.md
---
EOF2
cat >"${lwork}/docs/plans/fable-none.md" <<'EOF2'
---
plan: fable-none
urgency: normal
agent: fable
effort: high
scope: none
---
EOF2
commit_all "$lwork" "fable plans scoped to prose, or to nothing"
full="$(lint_ci)"; rc=$?
out="$(lint_section "$full")"
refute "fable is in the agent vocabulary" "agent 'fable' not one of" "$out"
refute "a fable plan scoped to prose is green" "fable-docs.md" "$out"
refute "a fable plan declaring scope: none is green" "fable-none.md" "$out"
if [ "$rc" -eq 0 ]; then
  pass "prose-scoped fable plans leave ci green"
else
  fail "prose-scoped fable plans leave ci green"
fi

cat >"${lwork}/docs/plans/fable-builds.md" <<'EOF2'
---
plan: fable-builds
urgency: normal
agent: fable
effort: high
scope: docs/x.md, joharness.sh
---
EOF2
cat >"${lwork}/docs/plans/fable-blank.md" <<'EOF2'
---
plan: fable-blank
urgency: normal
agent: fable
effort: high
scope: docs/x.md joharness.sh
---
EOF2
cat >"${lwork}/docs/plans/fable-dotdot.md" <<'EOF2'
---
plan: fable-dotdot
urgency: normal
agent: fable
effort: high
scope: docs/../joharness.sh
---
EOF2
cat >"${lwork}/docs/plans/fable-unscoped.md" <<'EOF2'
---
plan: fable-unscoped
urgency: normal
agent: fable
effort: high
---
EOF2
commit_all "$lwork" "fable plans that build, or cannot show they do not"
full="$(lint_ci)"; rc=$?
out="$(lint_section "$full")"
expect "a fable plan whose scope names code is red" \
  "fable-builds.md: fable is a judgement tier: this plan builds ('joharness.sh' in scope:)" "$out"
expect "a blank does not join two entries into one path under docs/" \
  "fable-blank.md: fable is a judgement tier: this plan builds ('joharness.sh' in scope:)" "$out"
expect "a .. segment does not escape the prose directories" \
  "fable-dotdot.md: fable is a judgement tier: this plan builds ('docs/../joharness.sh' in scope:)" "$out"
expect "a fable plan with no scope is red" \
  "fable-unscoped.md: fable is a judgement tier: scope: must show this plan builds nothing" "$out"
if [ "$rc" -ne 0 ]; then
  pass "a building fable plan fails ci"
else
  fail "a building fable plan fails ci"
fi
fixture_rm "$lwork" "drop the fable plans" docs/plans/fable-docs.md \
  docs/plans/fable-none.md docs/plans/fable-builds.md docs/plans/fable-blank.md \
  docs/plans/fable-dotdot.md docs/plans/fable-unscoped.md

# A `needs:` target that existed only on a side branch merged into main, read
# from a branch that then merged main in — the reconcile step 7 asks for. The
# branch is that merge's FIRST parent and both parents lack the file, so
# default history simplification follows the branch and never sees the
# side branch: the target read as "never existed", red, on every branch that
# reconciled after the target retired. `--full-history` reads it.
lint_main="$(git -C "$lwork" rev-parse --abbrev-ref HEAD)"
git -C "$lwork" checkout -qb lint-reconcile
printf 'x\n' >"${lwork}/reconcile.txt"
commit_all "$lwork" "a branch's own work"
git -C "$lwork" checkout -q "$lint_main"
git -C "$lwork" checkout -qb lint-side
printf -- '---\nplan: side-only\nurgency: normal\nagent: sonnet\neffort: high\n---\n' \
  >"${lwork}/docs/plans/side-only.md"
commit_all "$lwork" "a plan that lives only on a side branch"
fixture_rm "$lwork" "and retires there" docs/plans/side-only.md
git -C "$lwork" checkout -q "$lint_main"
git -C "$lwork" merge -q --no-ff -m "merge the side branch" lint-side
printf -- '---\nplan: needs-side\nurgency: normal\nagent: sonnet\neffort: high\nneeds: side-only\n---\n' \
  >"${lwork}/docs/plans/needs-side.md"
commit_all "$lwork" "a plan that needed it"
git -C "$lwork" checkout -q lint-reconcile
git -C "$lwork" merge -q --no-edit "$lint_main"
out="$(lint_section "$(lint_ci)")"
refute "a needs target retired on a merged side branch is not 'never existed' after a reconcile" \
  "needs 'side-only' — no such plan or requirement, never existed" "$out"
git -C "$lwork" checkout -q "$lint_main"
fixture_rm "$lwork" "drop the needing plan" docs/plans/needs-side.md

# A plan's `needs:` may name a requirement nobody has planned yet (issue
# #626): no DEAD for it. Once an open plan serves that requirement, a
# warning points at the narrower edge; it never reds.
printf -- '---\nrequirement: unplanned-layer\npriority: normal\n---\n' \
  >"${lwork}/docs/product/unplanned-layer.md"
printf -- '---\nplan: needs-layer\nurgency: normal\nagent: sonnet\neffort: high\nneeds: unplanned-layer\n---\n' \
  >"${lwork}/docs/plans/needs-layer.md"
commit_all "$lwork" "a plan that needs an unplanned requirement"
full="$(lint_ci)"
out="$(lint_section "$full")"
refute "needs naming an open requirement is no dead edge" \
  "needs 'unplanned-layer' — no such plan or requirement" "$out"
refute "needs naming an unplanned requirement warns nothing" \
  "needs requirement 'unplanned-layer'" "$out"
printf -- '---\nplan: one-clause\nurgency: normal\nagent: sonnet\neffort: high\nrequirement: unplanned-layer\n---\n' \
  >"${lwork}/docs/plans/one-clause.md"
commit_all "$lwork" "a plan now serves it"
out="$(lint_section "$(lint_ci)")"
expect "needs naming a requirement an open plan serves warns, naming the plan" \
  "needs requirement 'unplanned-layer', which open plan(s) one-clause serve" "$out"
refute "and it is still no dead edge" \
  "needs 'unplanned-layer' — no such plan or requirement" "$out"
printf -- '---\nplan: self-need\nurgency: normal\nagent: sonnet\neffort: high\nrequirement: docs/product/unplanned-layer.md\nneeds: unplanned-layer\n---\n' \
  >"${lwork}/docs/plans/self-need.md"
commit_all "$lwork" "a plan needing the requirement it serves"
out="$(lint_section "$(lint_ci)")"
expect "needs naming the requirement the plan serves is red, path form too" \
  "self-need.md: needs 'unplanned-layer', the requirement it serves" "$out"
fixture_rm "$lwork" "drop the self-need plan" docs/plans/self-need.md
fixture_rm "$lwork" "drop the requirement fixtures" docs/plans/needs-layer.md \
  docs/plans/one-clause.md docs/product/unplanned-layer.md
# A needed requirement since satisfied (deleted) is history, not a dead edge.
printf -- '---\nrequirement: done-layer\npriority: normal\n---\n' >"${lwork}/docs/product/done-layer.md"
commit_all "$lwork" "a requirement"
fixture_rm "$lwork" "satisfied" docs/product/done-layer.md
printf -- '---\nplan: after-done\nurgency: normal\nagent: sonnet\neffort: high\nneeds: done-layer\n---\n' \
  >"${lwork}/docs/plans/after-done.md"
commit_all "$lwork" "a plan that needed it"
out="$(lint_section "$(lint_ci)")"
refute "needs naming a satisfied requirement is no dead edge" \
  "needs 'done-layer' — no such plan or requirement" "$out"
fixture_rm "$lwork" "drop it" docs/plans/after-done.md

# `serves:` (#626): a plan names which of its requirement's clauses it serves.
# One 3-clause requirement feeds both readers below: the lint's clause count
# and the queue hook's PARTLY PLANNED label. The clauses are the top-level
# items of `## Satisfied when`; nested lines, fenced lines and items under
# another heading are not clauses, so a reader counting them reads 4+.
cat >"${lwork}/docs/product/three-clause.md" <<'EOF'
---
requirement: three-clause
priority: normal
---

## Goal

Fixture.

## Satisfied when

1. **First.** A numbered clause,
   continued on an indented line.
2. A second numbered clause.
   - a nested bullet, not a clause
- A third clause, a bullet.

```
- fenced, not a clause
```

## Constraints

- not a clause
EOF
printf -- '---\nplan: serves-one\nurgency: normal\nagent: sonnet\neffort: high\nrequirement: three-clause\nserves: 1\n---\n' \
  >"${lwork}/docs/plans/serves-one.md"
commit_all "$lwork" "a requirement one plan partly serves"
out="$(lint_section "$(lint_ci)")"
refute "serves: naming a clause in range is no red" "serves-one.md: serves" "$out"
# The value lint: out of range, empty, not a number, mixed with all, and
# serves: with no requirement: are each red. None of these names a clause of
# three-clause in range: retired, they would serve it in the history cases
# below.
# Plans reading `all` name another requirement: retired, they would still
# serve every clause of three-clause in the deletion cases below.
printf -- '---\nrequirement: other-clause\npriority: normal\n---\n\n## Satisfied when\n\n- one\n' \
  >"${lwork}/docs/product/other-clause.md"
printf -- '---\nplan: sv-range\nurgency: normal\nagent: sonnet\neffort: high\nrequirement: three-clause\nserves: 4\n---\n' \
  >"${lwork}/docs/plans/sv-range.md"
printf -- '---\nplan: sv-empty\nurgency: normal\nagent: sonnet\neffort: high\nrequirement: three-clause\nserves:\n---\n' \
  >"${lwork}/docs/plans/sv-empty.md"
printf -- '---\nplan: sv-word\nurgency: normal\nagent: sonnet\neffort: high\nrequirement: three-clause\nserves: two\n---\n' \
  >"${lwork}/docs/plans/sv-word.md"
printf -- '---\nplan: sv-mixed\nurgency: normal\nagent: sonnet\neffort: high\nrequirement: other-clause\nserves: all, 2\n---\n' \
  >"${lwork}/docs/plans/sv-mixed.md"
printf -- '---\nplan: sv-zero\nurgency: normal\nagent: sonnet\neffort: high\nrequirement: three-clause\nserves: 0\n---\n' \
  >"${lwork}/docs/plans/sv-zero.md"
printf -- '---\nplan: sv-noreq\nurgency: normal\nagent: sonnet\neffort: high\nserves: 1\n---\n' \
  >"${lwork}/docs/plans/sv-noreq.md"
printf -- '---\nplan: sv-tmpl\nurgency: normal\nagent: sonnet\neffort: high\nrequirement: none\nserves: all\n---\n' \
  >"${lwork}/docs/plans/sv-tmpl.md"
printf -- '---\nplan: sv-all\nurgency: normal\nagent: sonnet\neffort: high\nrequirement: other-clause\nserves: all\n---\n' \
  >"${lwork}/docs/plans/sv-all.md"
commit_all "$lwork" "serves: values"
full="$(lint_ci)"; rc=$?
out="$(lint_section "$full")"
expect "serves: past the clause count is red, naming the count" \
  "sv-range.md: serves clause '4' — requirement 'three-clause' has 3 clause(s)" "$out"
expect "serves: with no number is red, never read as all" \
  "sv-empty.md: serves: names no clause" "$out"
expect "a serves: value that is not a number is red" \
  "sv-word.md: serves 'two' — not a clause number" "$out"
expect "serves: mixing all and numbers is red" \
  "sv-mixed.md: serves mixes 'all'" "$out"
expect "serves: 0 is red: clauses count from 1" \
  "sv-zero.md: serves clause '0'" "$out"
expect "serves: with no requirement: is red" \
  "sv-noreq.md: serves '1' but no requirement:" "$out"
refute "serves: all is no red" "sv-all.md:" "$out"
refute "the template's serves: all beside requirement: none is no red" "sv-tmpl.md:" "$out"
if [ "$rc" -ne 0 ]; then pass "a bad serves: fails ci"; else fail "a bad serves: fails ci"; fi
fixture_rm "$lwork" "drop the serves: value fixtures" docs/plans/sv-range.md \
  docs/plans/sv-empty.md docs/plans/sv-word.md docs/plans/sv-mixed.md \
  docs/plans/sv-zero.md docs/plans/sv-noreq.md docs/plans/sv-all.md \
  docs/plans/sv-tmpl.md docs/product/other-clause.md

# The same fixture through the queue hook: listed and offered, the label
# naming the unserved clauses. origin/main is set here and dropped at the
# end of this block: every case above reads a tree with no base branch.
git -C "$lwork" update-ref refs/remotes/origin/main HEAD
qout="$(CLAUDE_PROJECT_DIR="$lwork" bash "${ROOT}/.agents/harness/queue-context.sh" 2>&1)"
expect "a requirement one plan partly serves is listed PARTLY PLANNED" \
  "docs/product/three-clause.md  [normal, PARTLY PLANNED: clauses 2, 3 unserved]" "$qout"
expect "and offered: the entrypoint sends a session to plan it" \
  "Entrypoint: GitHub issues, then UNPLANNED requirements above" "$qout"

# A branch that retires that plan and deletes the requirement is red: two
# clauses would go with it, unbuilt.
fixture_rm "$lwork" "retire serves-one and the requirement" \
  docs/plans/serves-one.md docs/product/three-clause.md
full="$(lint_ci)"; rc=$?
out="$(lint_section "$full")"
expect "deleting a requirement its plans served in part is red" \
  "docs/product/three-clause.md: deleted with clause(s) 2, 3 of 3 served by no plan's serves:" "$out"
if [ "$rc" -ne 0 ]; then pass "the partial deletion fails ci"; else fail "the partial deletion fails ci"; fi

# A plan past the pipe buffer still reads its own `serves:` (#963): piped to a
# reader that exits at the key, under pipefail it read as `serves: all`, and
# the deletion passed. Written by redirection: 1 MiB fits no argument.
git -C "$lwork" reset -q --hard origin/main
awk 'BEGIN { for (i = 0; i < 24000; i++) print "Filler line of a long plan body, padding it." }' \
  >>"${lwork}/docs/plans/serves-one.md"
commit_all "$lwork" "serves-one grows past 1 MiB"
fixture_rm "$lwork" "retire the large serves-one and the requirement" \
  docs/plans/serves-one.md docs/product/three-clause.md
out="$(lint_section "$(lint_ci)")"
expect "a plan over 1 MiB saying serves: 1 is not read as all (#963)" \
  "docs/product/three-clause.md: deleted with clause(s) 2, 3 of 3 served by no plan's serves:" "$out"

# The partial plan retired ALONE, as that red forces: no open plan names the
# requirement, and it is still PARTLY PLANNED, never UNPLANNED — the planner
# is told clause 1 stands built (r10).
git -C "$lwork" reset -q --hard origin/main
fixture_rm "$lwork" "retire serves-one alone" docs/plans/serves-one.md
git -C "$lwork" update-ref refs/remotes/origin/main HEAD
qout="$(CLAUDE_PROJECT_DIR="$lwork" bash "${ROOT}/.agents/harness/queue-context.sh" 2>&1)"
expect "partial plans all retired: still PARTLY PLANNED, the built clause not offered" \
  "docs/product/three-clause.md  [normal, PARTLY PLANNED: clauses 2, 3 unserved]" "$qout"
git -C "$lwork" reset -q --hard HEAD~1
git -C "$lwork" update-ref refs/remotes/origin/main HEAD

# A requirement deleted while a remaining plan reading `serves: all` still
# names it is red, naming the plan; deleted with its only plan, green.
printf -- '---\nrequirement: od-req\npriority: normal\n---\n\n## Satisfied when\n\n- one\n' \
  >"${lwork}/docs/product/od-req.md"
printf -- '---\nplan: od-plan\nurgency: normal\nagent: sonnet\neffort: high\nrequirement: od-req\nserves: all\n---\n' \
  >"${lwork}/docs/plans/od-plan.md"
commit_all "$lwork" "a requirement and its one plan, serves: all"
git -C "$lwork" update-ref refs/remotes/origin/main HEAD
fixture_rm "$lwork" "delete the requirement, leave its plan" docs/product/od-req.md
full="$(lint_ci)"; rc=$?
out="$(lint_section "$full")"
expect "deleting a requirement an open serves: all plan names is red" \
  "docs/product/od-req.md: deleted while open plan(s) od-plan name it" "$out"
if [ "$rc" -ne 0 ]; then pass "the straggler deletion fails ci"; else fail "the straggler deletion fails ci"; fi
git -C "$lwork" reset -q --hard origin/main
fixture_rm "$lwork" "delete the requirement with its only plan" \
  docs/product/od-req.md docs/plans/od-plan.md
out="$(lint_section "$(lint_ci)")"
refute "deleting the requirement with its only plan is no red" "deleted while open plan" "$out"
git -C "$lwork" reset -q --hard origin/main
git -C "$lwork" reset -q --hard HEAD~1
git -C "$lwork" update-ref refs/remotes/origin/main HEAD

# A retire and a similar new plan in ONE commit is a rename to git's default
# diff; the retirement still counts (r12). serves-one (1) becomes
# serves-two (2), then a branch retires serves-two beside serves-three (3).
git -C "$lwork" reset -q --hard origin/main
git -C "$lwork" rm -q docs/plans/serves-one.md
mkdir -p "${lwork}/docs/plans"
printf -- '---\nplan: serves-two\nurgency: normal\nagent: sonnet\neffort: high\nrequirement: three-clause\nserves: 2\n---\n' \
  >"${lwork}/docs/plans/serves-two.md"
printf -- '---\nplan: serves-three\nurgency: normal\nagent: sonnet\neffort: high\nrequirement: three-clause\nserves: 3\n---\n' \
  >"${lwork}/docs/plans/serves-three.md"
commit_all "$lwork" "serves-one retired, serves-two and serves-three added, one commit"
if git -C "$lwork" show --name-status --format= HEAD | grep -q '^R'; then
  pass "the fixture commit reads as a rename to git"
else
  fail "the fixture commit reads as a rename to git (the r3 case proves nothing)"
fi
git -C "$lwork" update-ref refs/remotes/origin/main HEAD
qout="$(CLAUDE_PROJECT_DIR="$lwork" bash "${ROOT}/.agents/harness/queue-context.sh" 2>&1)"
expect "the hook lists the open plans" "docs/plans/serves-two.md  [" "$qout"
refute "a retirement git reads as a rename still serves its clause in the queue" \
  "three-clause.md" "$qout"
fixture_rm "$lwork" "retire the rest and the requirement" docs/plans/serves-two.md \
  docs/plans/serves-three.md docs/product/three-clause.md
out="$(lint_section "$(lint_ci)")"
refute "and in the deletion check" "three-clause.md: deleted" "$out"
git -C "$lwork" reset -q --hard HEAD~2
git -C "$lwork" update-ref refs/remotes/origin/main HEAD


# A plan retired BEFORE the branch counts: clause 1 served by a plan retired
# on the base, 2 and 3 by the plan this branch retires. History, read the
# way lint_existed reads it.
git -C "$lwork" reset -q --hard origin/main
fixture_rm "$lwork" "serves-one retired on the base" docs/plans/serves-one.md
printf -- '---\nplan: serves-rest\nurgency: normal\nagent: sonnet\neffort: high\nrequirement: three-clause\nserves: 2,3\n---\n' \
  >"${lwork}/docs/plans/serves-rest.md"
# serves-one back with serves: 1, then retired, so its last content serves 1.
printf -- '---\nplan: serves-one\nurgency: normal\nagent: sonnet\neffort: high\nrequirement: three-clause\nserves: 1\n---\n' \
  >"${lwork}/docs/plans/serves-one.md"
commit_all "$lwork" "serves-one again, serves-rest"
fixture_rm "$lwork" "serves-one retired" docs/plans/serves-one.md
git -C "$lwork" update-ref refs/remotes/origin/main HEAD
qout="$(CLAUDE_PROJECT_DIR="$lwork" bash "${ROOT}/.agents/harness/queue-context.sh" 2>&1)"
expect "the hook lists the open plan" "docs/plans/serves-rest.md  [" "$qout"
refute "a clause a retired plan served is not offered again (r1)" \
  "three-clause.md" "$qout"
fixture_rm "$lwork" "retire serves-rest and the requirement" \
  docs/plans/serves-rest.md docs/product/three-clause.md
out="$(lint_section "$(lint_ci)")"
refute "a clause served by a plan retired before the branch counts" \
  "three-clause.md: deleted" "$out"

# Shallow: plans retired before the cut are invisible, so the red is a warn.
lpshallow="${TMP}/lintpartlyshallow"
# Two commits deep: the branch's retire and the base tip, which the cut makes
# a root, so the base tip's own retirement of serves-one reads as nothing.
if git clone -q --depth 2 --branch main "file://${lwork}" "$lpshallow" 2>/dev/null &&
   git -C "$lpshallow" update-ref refs/remotes/origin/main HEAD^ 2>/dev/null; then
  out="$(CLAUDE_PROJECT_DIR="$lpshallow" JOHARNESS_CONF="${lpshallow}/joharness.conf" \
    GITHUB_ACTIONS='' "${lpshallow}/joharness.sh" ci 2>&1 |
    sed -n '/== graph lint/,/^$/p')"
  expect "shallow history degrades the partial-deletion red to a warning" \
    "three-clause.md: deleted, clause(s) 1 unserved by the plans visible here (shallow history)" "$out"
  refute "and calls nothing DEAD for it" "DEAD docs/product/three-clause.md" "$out"
else
  skip "shallow-history partial-deletion degrade" "file:// shallow clone unavailable here"
fi
# The same with no serves: behaves exactly as today: silent in the queue,
# and its deletion is the satisfied case. LAST of the history cases: the
# plan it retires reads `all`, and every later read of this line would
# count that `all` and prove nothing.
git -C "$lwork" reset -q --hard origin/main
sed -i.bak '/^serves:/d' "${lwork}/docs/plans/serves-rest.md" && rm -f "${lwork}/docs/plans/serves-rest.md.bak"
commit_all "$lwork" "no serves: means all"
git -C "$lwork" update-ref refs/remotes/origin/main HEAD
qout="$(CLAUDE_PROJECT_DIR="$lwork" bash "${ROOT}/.agents/harness/queue-context.sh" 2>&1)"
# Positive control: the hook ran and listed its plan, so the refute below
# reads a listing, not an early exit (r18).
expect "the hook lists the open plan" "docs/plans/serves-rest.md  [" "$qout"
refute "a requirement served by a plan with no serves: is silent" "three-clause.md" "$qout"
fixture_rm "$lwork" "retire the plan and the requirement" \
  docs/plans/serves-rest.md docs/product/three-clause.md
out="$(lint_section "$(lint_ci)")"
refute "deleting it with a no-serves: plan is today's satisfied case" \
  "three-clause.md: deleted" "$out"

git -C "$lwork" update-ref -d refs/remotes/origin/main

# The heading matches case-blind: `## Satisfied When` holds clauses too
# (r16).
printf -- '---\nrequirement: cased\npriority: normal\n---\n\n## Satisfied When\n\n- one\n- two\n' \
  >"${lwork}/docs/product/cased.md"
printf -- '---\nplan: cased-one\nurgency: normal\nagent: sonnet\neffort: high\nrequirement: cased\nserves: 2\n---\n' \
  >"${lwork}/docs/plans/cased-one.md"
commit_all "$lwork" "a requirement with a capitalised heading"
out="$(lint_section "$(lint_ci)")"
refute "a clause under a capitalised heading is in range" "cased-one.md: serves" "$out"
qout="$(CLAUDE_PROJECT_DIR="$lwork" bash "${ROOT}/.agents/harness/queue-context.sh" 2>&1)"
expect "and the queue counts it" "docs/product/cased.md  [normal, PARTLY PLANNED: clause 1 unserved]" "$qout"
fixture_rm "$lwork" "drop the cased fixtures" docs/plans/cased-one.md docs/product/cased.md

# A reused stem (r20): `reused` once had two clauses, both built and retired
# with it; a NEW `reused` has three and one open plan serving 3. The old
# plans' `serves:` predate the new file and serve none of its clauses.
printf -- '---\nrequirement: reused\npriority: normal\n---\n\n## Satisfied when\n\n- old one\n- old two\n' \
  >"${lwork}/docs/product/reused.md"
printf -- '---\nplan: ru-a\nurgency: normal\nagent: sonnet\neffort: high\nrequirement: reused\nserves: 1\n---\n' \
  >"${lwork}/docs/plans/ru-a.md"
printf -- '---\nplan: ru-b\nurgency: normal\nagent: sonnet\neffort: high\nrequirement: reused\nserves: 2\n---\n' \
  >"${lwork}/docs/plans/ru-b.md"
commit_all "$lwork" "the old reused requirement and its plans"
fixture_rm "$lwork" "the old reused requirement, satisfied" docs/plans/ru-a.md \
  docs/plans/ru-b.md docs/product/reused.md
printf -- '---\nrequirement: reused\npriority: normal\n---\n\n## Satisfied when\n\n- new one\n- new two\n- new three\n' \
  >"${lwork}/docs/product/reused.md"
printf -- '---\nplan: ru-c\nurgency: normal\nagent: sonnet\neffort: high\nrequirement: reused\nserves: 3\n---\n' \
  >"${lwork}/docs/plans/ru-c.md"
commit_all "$lwork" "a new requirement on the old stem"
git -C "$lwork" update-ref refs/remotes/origin/main HEAD
qout="$(CLAUDE_PROJECT_DIR="$lwork" bash "${ROOT}/.agents/harness/queue-context.sh" 2>&1)"
expect "a reused stem inherits no clause from the old requirement's plans" \
  "docs/product/reused.md  [normal, PARTLY PLANNED: clauses 1, 2 unserved]" "$qout"
fixture_rm "$lwork" "retire ru-c and the new requirement" docs/plans/ru-c.md \
  docs/product/reused.md
out="$(lint_section "$(lint_ci)")"
expect "and deleting the new one is red for the clauses only the old plans served" \
  "docs/product/reused.md: deleted with clause(s) 1, 2 of 3" "$out"
git -C "$lwork" reset -q --hard origin/main

# A requirement moved to a similar new file is still deleted (r21): git's
# default diff reads the pair as a rename.
git -C "$lwork" rm -q docs/plans/ru-c.md
mkdir -p "${lwork}/docs/plans"
git -C "$lwork" mv docs/product/reused.md docs/product/reused-moved.md
printf -- '- new four\n' >>"${lwork}/docs/product/reused-moved.md"
commit_all "$lwork" "retire ru-c, move the requirement"
if git -C "$lwork" diff --name-status origin/main HEAD -- docs/product | grep -q '^R'; then
  pass "the move reads as a rename to git"
else
  fail "the move reads as a rename to git (the r21 case proves nothing)"
fi
out="$(lint_section "$(lint_ci)")"
expect "a requirement moved to a similar file is checked as deleted" \
  "docs/product/reused.md: deleted with clause(s) 1, 2 of 3" "$out"
git -C "$lwork" reset -q --hard origin/main
fixture_rm "$lwork" "drop the reused fixtures" docs/plans/ru-c.md docs/product/reused.md
git -C "$lwork" update-ref -d refs/remotes/origin/main

# A `needs:` cycle across node types never drains and every edge passes on
# its own (#626). Each cycle is named once, with the files.
mkplan() { printf -- '---\nplan: %s\nurgency: normal\nagent: sonnet\neffort: high\n%s\n---\n' \
  "$1" "$2" >"${lwork}/docs/plans/$1.md"; }
mkplan cyc-p 'needs: cyc-r'
printf -- '---\nrequirement: cyc-r\npriority: normal\nneeds: cyc-p\n---\n' >"${lwork}/docs/product/cyc-r.md"
commit_all "$lwork" "plan and requirement need each other"
out="$(lint_section "$(lint_ci)")"
expect "plan -> requirement -> plan is red, naming both files" \
  "needs cycle: docs/plans/cyc-p.md -> docs/product/cyc-r.md -> docs/plans/cyc-p.md" "$out"
expect "and the cycle is named once" "1" "$(grep -c 'needs cycle' <<<"$out")"
fixture_rm "$lwork" "drop the pair" docs/plans/cyc-p.md docs/product/cyc-r.md
mkplan loop-a 'needs: loop-b'
mkplan loop-b 'needs: loop-c'
mkplan loop-c 'needs: loop-a'
commit_all "$lwork" "three plans in a ring"
out="$(lint_section "$(lint_ci)")"
expect "plan -> plan -> plan is red" \
  "needs cycle: docs/plans/loop-a.md -> docs/plans/loop-b.md -> docs/plans/loop-c.md -> docs/plans/loop-a.md" "$out"
fixture_rm "$lwork" "drop the ring" docs/plans/loop-a.md docs/plans/loop-b.md docs/plans/loop-c.md
mkplan self-a 'needs: self-a'
commit_all "$lwork" "a plan needing itself"
out="$(lint_section "$(lint_ci)")"
expect "a plan needing itself is a cycle, named once" "1" "$(grep -c 'needs cycle' <<<"$out")"
fixture_rm "$lwork" "drop the self-edge" docs/plans/self-a.md
mkplan chain-a 'needs: chain-b'
mkplan chain-b 'needs: chain-c'
mkplan chain-c 'needs: none'
commit_all "$lwork" "a chain"
out="$(lint_section "$(lint_ci)")"
refute "a chain with no cycle stays clean" "needs cycle" "$out"
fixture_rm "$lwork" "drop the chain" docs/plans/chain-a.md docs/plans/chain-b.md docs/plans/chain-c.md
# A requirement needing itself stays one red, not a cycle line too.
printf -- '---\nrequirement: self-r\npriority: normal\nneeds: self-r\n---\n' >"${lwork}/docs/product/self-r.md"
commit_all "$lwork" "a requirement needing itself"
out="$(lint_section "$(lint_ci)")"
expect "a requirement needing itself is red" "names itself" "$out"
refute "and no cycle line repeats it" "needs cycle" "$out"
fixture_rm "$lwork" "drop it" docs/product/self-r.md

# Shipped docs name no plan stem.
mkdir -p "${lwork}/.agents/docs"
printf 'It is a plan: `foo-bar` here.\n' >"${lwork}/.agents/docs/x.md"
commit_all "$lwork" "doc names a plan stem"
out="$(lint_section "$(lint_ci)")"
expect "a shipped doc naming 'a plan: stem' is red, naming the stem" "names plan 'foo-bar'" "$out"
printf 'See plan `foo-bar` here.\n' >"${lwork}/.agents/docs/x.md"
commit_all "$lwork" "plan stem, no colon"
out="$(lint_section "$(lint_ci)")"
expect "a shipped doc naming 'plan stem' is red" "names plan 'foo-bar'" "$out"
printf 'See plan `<stem>` and a `plan:` line.\n' >"${lwork}/.agents/docs/x.md"
commit_all "$lwork" "placeholder only"
out="$(lint_section "$(lint_ci)")"
refute "a placeholder or bare 'plan:' is not a stem" "names plan" "$out"
printf 'See plan `foo-bar` here.\n' >"${lwork}/docs/x.md"
rm "${lwork}/.agents/docs/x.md"
commit_all "$lwork" "stem outside shipped docs"
out="$(lint_section "$(lint_ci)")"
refute "the same text outside shipped paths is not red" "names plan" "$out"
fixture_rm "$lwork" "drop it" docs/x.md
# Word boundary: "explan `zz`" is not a plan stem; the root AGENTS.md is the consumer's own.
printf 'an explan `zz` here.\n' >"${lwork}/.agents/docs/x.md"
printf 'See plan `foo-bar` here.\n' >"${lwork}/AGENTS.md"
commit_all "$lwork" "boundary and root AGENTS.md"
out="$(lint_section "$(lint_ci)")"
refute "a word ending in plan is not a plan stem, nor is the root AGENTS.md" "names plan" "$out"
fixture_rm "$lwork" "drop them" .agents/docs/x.md AGENTS.md

# Conflict markers and repeated keys in frontmatter. The reader keeps a key's
# first value, so without the red lint states one side as the edge. Each case
# matches the new message, never the path alone.
printf -- '---\nplan: side-a\nurgency: normal\nagent: sonnet\neffort: low\n---\n' >"${lwork}/docs/plans/side-a.md"
printf -- '---\nplan: side-b\nurgency: normal\nagent: sonnet\neffort: low\n---\n' >"${lwork}/docs/plans/side-b.md"
fm_conflict='<<<<<<< HEAD\nneeds: side-a\n||||||| base\nneeds: none\n=======\nneeds: side-b\n>>>>>>> origin/main\n'
printf -- '---\nplan: torn\nurgency: normal\nagent: sonnet\neffort: low\n%b---\n' "$fm_conflict" >"${lwork}/docs/plans/torn.md"
printf -- '---\nworkstream: torn-ws\nstatus: in-progress\n%b---\n' "$fm_conflict" >"${lwork}/docs/handover/torn-ws.md"
printf -- '---\nplan: twice\nurgency: normal\nagent: sonnet\neffort: low\nneeds: side-a\nneeds: side-b\n---\n' >"${lwork}/docs/plans/twice.md"
printf -- '<<<<<<< HEAD\n---\nplan: top\nurgency: normal\nagent: sonnet\neffort: low\n---\n' >"${lwork}/docs/plans/top.md"
printf -- '<<<<<<< HEAD\n---\nresearch: top-q\n---\n' >"${lwork}/docs/research/top-q.md"
printf -- '---\nplan: quoter\nurgency: normal\nagent: sonnet\neffort: low\n---\n\n```\n<<<<<<< HEAD\n||||||| base\n=======\n>>>>>>> origin/main\nplan: quoter\n```\n' >"${lwork}/docs/plans/quoter.md"
# One marker form a file: a half-removed conflict leaves only that line.
fm_i=0
for fm_mark in '|||||||' '=======\r' '>>>>>>> origin/main'; do
  fm_i=$((fm_i + 1))
  printf -- '---\nplan: half-%s\nurgency: normal\nagent: sonnet\neffort: low\n%b\n---\n' \
    "$fm_i" "$fm_mark" >"${lwork}/docs/plans/half-${fm_i}.md"
done
printf -- '---\nrequirement: torn-r\npriority: normal\n=======\n---\n' >"${lwork}/docs/product/torn-r.md"
printf -- '---\nresearch: torn-q\nurgency: normal\nagent: opus\neffort: high\nagent: opus\ngraduates: joharness.sh\n---\n' \
  >"${lwork}/docs/research/torn-q.md"
commit_all "$lwork" "torn frontmatter"
# No conf: what a consumer's ci says.
out="$(lint_section "$(lint_ci)")"
expect "a plan with a conflicted needs: is red" \
  "DEAD docs/plans/torn.md: conflict marker on line 6" "$out"
expect "a workstream file the same" \
  "DEAD docs/handover/torn-ws.md: conflict marker on line 4" "$out"
expect "a repeated key with no marker is red" \
  "DEAD docs/plans/twice.md: duplicate key 'needs' on line 7" "$out"
expect "a marker on line 1 of a plan is red" \
  "DEAD docs/plans/top.md: conflict marker on line 1" "$out"
expect "and of a research node no plan routes to" \
  "DEAD docs/research/top-q.md: conflict marker on line 1" "$out"
for fm_i in 1 2 3; do
  expect "a lone marker of form ${fm_i} is red" \
    "DEAD docs/plans/half-${fm_i}.md: conflict marker on line 6" "$out"
done
expect "a requirement the same" \
  "DEAD docs/product/torn-r.md: conflict marker on line 4" "$out"
expect "a research node's frontmatter below line 1 the same" \
  "DEAD docs/research/torn-q.md: duplicate key 'agent' on line 6" "$out"
refute "markers quoted in a node's body stay green" "docs/plans/quoter.md:" "$out"
# As canonical: only there can a node be called a stray document.
printf 'JOHARNESS_CANONICAL=1\n' >"${lwork}/joharness.conf"
out="$(lint_section "$(lint_ci)")"
expect "canonical reds the unread node too" \
  "DEAD docs/research/top-q.md: conflict marker on line 1" "$out"
refute "an unread node is not also called a document" \
  "docs/research/top-q.md: a document" "$out"
rm -f "${lwork}/joharness.conf"
fixture_rm "$lwork" "drop them" docs/plans/side-a.md docs/plans/side-b.md docs/plans/torn.md \
  docs/handover/torn-ws.md docs/plans/twice.md docs/plans/top.md docs/research/top-q.md docs/plans/quoter.md \
  docs/plans/half-1.md docs/plans/half-2.md docs/plans/half-3.md docs/product/torn-r.md docs/research/torn-q.md

# A docs/ name git quotes even with core.quotePath=false (issue 1047). Its own
# fixture: it needs an origin, and $lwork is read by later topics.
qnwork="${TMP}/qnwork"
git init -q --bare "${TMP}/qnorigin.git"
git init -q "$qnwork"
git -C "$qnwork" symbolic-ref HEAD refs/heads/main
mkdir -p "${qnwork}/.agents/harness" "${qnwork}/.agents/env/none"
cp "${ROOT}/joharness.sh" "${qnwork}/joharness.sh"
cp "${lwork}/.agents/harness/selftest.sh" "${qnwork}/.agents/harness/selftest.sh"
commit_all "$qnwork" "scratch harness"
git -C "$qnwork" remote add origin "${TMP}/qnorigin.git"
git -C "$qnwork" push -qu origin main
git -C "$qnwork" checkout -qb qnfeat
qn_ci() { CLAUDE_PROJECT_DIR="$qnwork" JOHARNESS_CONF="${qnwork}/joharness.conf" \
  GITHUB_ACTIONS='' "${qnwork}/joharness.sh" ci 2>&1; }

mkdir -p "${qnwork}/docs/handover" "${qnwork}/docs/plans"
printf -- '---\nworkstream: q\nstatus: in-progress\n---\n' >"${qnwork}/docs/handover/a\"b.md"
commit_all "$qnwork" "a quoted workstream name"
out="$(qn_ci)"
expect "a docs/handover name holding a quote reds ci" "ci: FAIL (1: quoted names)" "$out"
expect "and is named" 'docs/handover/a"b.md: git quotes this name' "$out"
git -C "$qnwork" rm -q 'docs/handover/a"b.md'
git -C "$qnwork" commit -qm "drop it"

mkdir -p "${qnwork}/docs/plans"
printf -- '---\nplan: t\nurgency: normal\nagent: sonnet\neffort: low\n---\n' \
  >"${qnwork}/docs/plans/a"$'\t'"b.md"
commit_all "$qnwork" "a plan name holding a tab"
out="$(qn_ci)"
expect "a plan name holding a tab reds ci" "ci: FAIL (1: quoted names)" "$out"
expect "and is named, the tab shown as ?" "docs/plans/a?b.md: git quotes this name" "$out"

git -C "$qnwork" push -q origin qnfeat:main
git -C "$qnwork" fetch -q origin
printf 'more\n' >"${qnwork}/code.txt"
commit_all "$qnwork" "work after the base holds it"
out="$(qn_ci)"
expect "a quoted name the merge base holds is warned" \
  "Reported, not failed: the merge base already holds it" "$out"
expect "and ci passes" "ci: pass" "$out"

# Not valid UTF-8: git prints the name bare and a locale `grep` drops it.
qn_bad="docs/handover/a"$'\377'"b.md"
mkdir -p "${qnwork}/docs/handover"
# Through the index where the filesystem refuses the bytes.
if printf -- '---\nworkstream: q\nstatus: in-progress\n---\n' >"${qnwork}/${qn_bad}" 2>/dev/null; then
  git -C "$qnwork" add -- "$qn_bad"
else
  git -C "$qnwork" update-index --add --cacheinfo \
    "100644,$(printf 'x\n' | git -C "$qnwork" hash-object -w --stdin),${qn_bad}"
fi
git -C "$qnwork" commit -qm "a workstream name that is not UTF-8"
out="$(qn_ci)"
expect "a docs/ name that is not UTF-8 reds ci" "ci: FAIL (1: quoted names)" "$out"
expect "and is named" "${qn_bad}: this name is not UTF-8" "$out"
git -C "$qnwork" rm -q --cached -- "$qn_bad"
rm -f "${qnwork}/${qn_bad}"
git -C "$qnwork" commit -qm "drop it"

# Bidi and C1 bytes in node text and names print as `?` (issue #1049): every
# finding, and the plan stem and scope text `plans on this branch`, `ship
# scope` print.
_gb=$'\342\200\256'
_gmain="$(git -C "$lwork" rev-parse -q --verify refs/remotes/origin/main)" || _gmain=""
git -C "$lwork" update-ref refs/remotes/origin/main HEAD
_ghead="$(git -C "$lwork" rev-parse HEAD)"
printf -- '---\nworkstream: bidi-ws\nstatus: in-progress\nagent: op%s\n---\n' "$_gb" \
  >"${lwork}/docs/handover/bidi-ws.md"
out="$(lint_ci)"
refute "a bidi agent: value prints no bidi bytes" "$_gb" "$out"
expect "and the finding shows '?' in its place" "agent 'op?' not one of" "$out"
rm -f "${lwork}/docs/handover/bidi-ws.md"

_gs="bi${_gb}di"
mkdir -p "${lwork}/.agents/scripts"
cp "${ROOT}/.agents/scripts/sync-to-consumer.sh" "${lwork}/.agents/scripts/"
printf 'JOHARNESS_CANONICAL=1\n' >"${lwork}/joharness.conf"
printf -- '---\nplan: %s\nurgency: normal\nagent: sonnet\neffort: e%s\nscope: joharness.sh, .agents/harness/%s.sh\n---\n\n## Where to look\n\n- `gone/%s.sh`\n' \
  "$_gs" "$_gb" "$_gs" "$_gs" >"${lwork}/docs/plans/${_gs}.md"
printf -- '- %s PR%s\n' "$_gs" "$_gb" >"${lwork}/docs/plans/RETIRED.md"
commit_all "$lwork" "a plan with bidi bytes in its name"
out="$(lint_ci)"
expect "the graph lint reds the plan by its escaped name" \
  "docs/plans/bi?di.md: effort 'e?' not one of" "$out"
expect "plans on this branch names it escaped" \
  'docs/plans/bi?di.md: no "## Assumptions" heading' "$out"
expect "its repair line is escaped" "bi?di: anchor 'gone/bi?di.sh' not in the tree" "$out"
expect "its ledger line is escaped" "bi?di: already retired by PR? in this branch's own" "$out"
expect "ship scope names it and its scope escaped" \
  "bi?di: SHIPS to consumers — joharness.sh, .agents/harness/bi?di.sh" "$out"
refute "no section of that run holds the bidi bytes" "$_gb" "$out"
# The base branch's ledger is the other `already retired` line: main one commit
# aside of the branch, its ledger listing the stem.
git -C "$lwork" update-ref refs/remotes/origin/main \
  "$(git -C "$lwork" commit-tree 'HEAD^{tree}' -p 'HEAD~1' -m 'main retired it')"
out="$(lint_ci)"
expect "the base ledger line is escaped" \
  "bi?di: already retired by PR? (docs/plans/RETIRED.md on origin/main)" "$out"
refute "and that run holds no bidi bytes either" "$_gb" "$out"
git -C "$lwork" reset -q --hard "$_ghead"
rm -rf "${lwork}/.agents/scripts" "${lwork}/joharness.conf"
# The reset takes a directory it emptied with it, and clerk writes into these.
mkdir -p "${lwork}/docs/plans" "${lwork}/docs/handover"
if [ -n "$_gmain" ]; then git -C "$lwork" update-ref refs/remotes/origin/main "$_gmain"
else git -C "$lwork" update-ref -d refs/remotes/origin/main; fi

# A dangling symlink node is read as empty: no shell or awk error names it raw
# (issue #1056). The deleted requirement and the `needs:` of one send every
# plan reader over it; canonical makes the research node print.
_dc=$'\302\233'
_dmain="$(git -C "$lwork" rev-parse -q --verify refs/remotes/origin/main)" || _dmain=""
_dhead="$(git -C "$lwork" rev-parse HEAD)"
mkdir -p "${lwork}/docs/research" "${lwork}/docs/product"
printf '## Satisfied when\n\n- one\n' >"${lwork}/docs/product/dgone.md"
printf '# kept\n' >"${lwork}/docs/product/dkept.md"
commit_all "$lwork" "two requirements"
git -C "$lwork" update-ref refs/remotes/origin/main HEAD
_dlinks=1
for _d in handover plans research product; do
  ln -s /nonexistent "${lwork}/docs/${_d}/x${_dc}y.md" 2>/dev/null || _dlinks=0
done
if [ "$_dlinks" -eq 1 ]; then
  git -C "$lwork" rm -q docs/product/dgone.md
  mkdir -p "${lwork}/docs/plans"
  printf -- '---\nplan: r%s\nurgency: normal\nagent: sonnet\neffort: low\nneeds: dkept\n---\n' \
    "$_dc" >"${lwork}/docs/plans/r${_dc}.md"
  printf 'JOHARNESS_CANONICAL=1\n' >"${lwork}/joharness.conf"
  commit_all "$lwork" "dangling nodes"
  full="$(CLAUDE_PROJECT_DIR="$lwork" JOHARNESS_CONF="${lwork}/joharness.conf" \
    GITHUB_ACTIONS='' "${lwork}/joharness.sh" ci -v 2>&1)"
  out="$(lint_section "$full")"
  for _d in handover plans research product; do
    expect "graph lint names the dangling ${_d} node escaped" "docs/${_d}/x?y.md" "$out"
  done
  expect "dangling node: the handover reds" "docs/handover/x?y.md: unreadable" "$out"
  _dp="$(sed -n '/== plans on this branch/,/^$/p' <<<"$full")"
  expect "plans on this branch prints, its added plan escaped" \
    'docs/plans/r?.md: no "## Assumptions" heading' "$_dp"
  for _s in "$out" "$_dp"; do
    refute "dangling node: no raw C1 bytes" "$_dc" "$_s"
    refute "dangling node: no shell open error" "No such file" "$_s"
    refute "dangling node: no awk open error" "cannot open" "$_s"
  done
else
  skip "a dangling node prints no raw name" "no symlinks here"
fi
git -C "$lwork" reset -q --hard "$_dhead"
rm -f "${lwork}/joharness.conf" "${lwork}"/docs/*/"x${_dc}y.md"
mkdir -p "${lwork}/docs/plans" "${lwork}/docs/handover"
if [ -n "$_dmain" ]; then git -C "$lwork" update-ref refs/remotes/origin/main "$_dmain"
else git -C "$lwork" update-ref -d refs/remotes/origin/main; fi

# A node that is a directory, or a symlink to one, passes -r: awk must never
# get it, nor a redirect open it (issue #1061). The awk shim logs what reaches
# it, since mawk prints no name and gawk prints it raw.
_ddshim="${TMP}/awkshim"
mkdir -p "$_ddshim"
_ddreal="$(command -v awk)"
cat >"${_ddshim}/awk" <<SHIM
#!/usr/bin/env bash
: >"${_ddshim}/ran"
for a in "\$@"; do
  case "\$a" in
    docs/* | */docs/*) [ -d "\$a" ] && printf '%s\n' "\$a" >>"${_ddshim}/log" ;;
  esac
done
exec "${_ddreal}" "\$@"
SHIM
chmod +x "${_ddshim}/awk"
: >"${_ddshim}/log"
_dmain="$(git -C "$lwork" rev-parse -q --verify refs/remotes/origin/main)" || _dmain=""
_dhead="$(git -C "$lwork" rev-parse HEAD)"
git -C "$lwork" update-ref refs/remotes/origin/main HEAD
mkdir -p "${lwork}/ddtarget"
printf 'x\n' >"${lwork}/ddtarget/f"
_ddlinks=1
for _d in plans research handover product; do
  mkdir -p "${lwork}/docs/${_d}/d${_dc}y.md"
  printf 'x\n' >"${lwork}/docs/${_d}/d${_dc}y.md/f"
  ln -s ../../ddtarget "${lwork}/docs/${_d}/s${_dc}y.md" 2>/dev/null || _ddlinks=0
done
printf 'JOHARNESS_CANONICAL=1\n' >"${lwork}/joharness.conf"
commit_all "$lwork" "directory nodes"
full="$(PATH="${_ddshim}:${PATH}" CLAUDE_PROJECT_DIR="$lwork" \
  JOHARNESS_CONF="${lwork}/joharness.conf" GITHUB_ACTIONS='' \
  "${lwork}/joharness.sh" ci -v 2>&1)"
out="$(lint_section "$full")"
expect "the awk shim is the awk ci ran" "ran" "$(ls "$_ddshim")"
expect "directory node: the awk log is empty" "log=[]" "log=[$(cat "${_ddshim}/log")]"
refute "directory node: no shell read error" "Is a directory" "$full"
refute "directory node: no gawk warning" "is a directory: skipped" "$full"
refute "directory node: no raw C1 bytes" "$_dc" "$full"
for _d in plans research handover; do
  expect "graph lint names the ${_d} directory node escaped" "docs/${_d}/d?y.md" "$out"
  if [ "$_ddlinks" -eq 1 ]; then
    expect "and the ${_d} symlink to one" "docs/${_d}/s?y.md" "$out"
  else
    skip "a ${_d} symlink to a directory is named escaped" "no symlinks here"
  fi
done
# Named is not enough: a plan, requirement or research node that is a
# directory must red (issue #1065).
expect "directory node: the plan reds" "docs/plans/d?y.md: unreadable" "$out"
expect "directory node: the requirement reds" "docs/product/d?y.md: unreadable" "$out"
expect "directory node: the handover reds" "docs/handover/d?y.md: unreadable" "$out"
if [ "$_ddlinks" -eq 1 ]; then
  expect "and the requirement symlink to one reds" "docs/product/s?y.md: unreadable" "$out"
  expect "and the plan symlink to one reds" "docs/plans/s?y.md: unreadable" "$out"
  expect "and the handover symlink to one reds" "docs/handover/s?y.md: unreadable" "$out"
else
  skip "a requirement symlink to a directory reds" "no symlinks here"
fi
# A consumer counts a research file with no key as a document: red there too.
: >"${lwork}/joharness.conf"
commit_all "$lwork" "directory nodes, consumer"
out="$(lint_section "$(CLAUDE_PROJECT_DIR="$lwork" \
  JOHARNESS_CONF="${lwork}/joharness.conf" GITHUB_ACTIONS='' \
  "${lwork}/joharness.sh" ci -v 2>&1)")"
expect "directory node, consumer: the research node reds" "docs/research/d?y.md: unreadable" "$out"
if [ "$_ddlinks" -eq 1 ]; then
  expect "and the research symlink to one reds" "docs/research/s?y.md: unreadable" "$out"
else
  skip "a research symlink to a directory reds" "no symlinks here"
fi
git -C "$lwork" reset -q --hard "$_dhead"
rm -rf "${lwork}/joharness.conf" "${lwork}/ddtarget" \
  "${lwork}"/docs/*/"d${_dc}y.md" "${lwork}"/docs/*/"s${_dc}y.md"
mkdir -p "${lwork}/docs/plans" "${lwork}/docs/handover"
if [ -n "$_dmain" ]; then git -C "$lwork" update-ref refs/remotes/origin/main "$_dmain"
else git -C "$lwork" update-ref -d refs/remotes/origin/main; fi
