---
plan: manager-search-before-block
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
issue: 901
scope: shared:.agents/docs/manager-reference.md, .claude/agents/challenger.md, .agents/docs/subagents.md, shared:.agents/harness/selftest/orchestrated.sh
---

## Goal

Managers park on the human for questions the repository already answers, or
because the item is too large for one session (issue 901, § 3). The requester's
measurement of one consumer, 2026-11-30 to 2026-12-21, not re-taken here: 17
`product:` blocks, 605 hours parked, about 308 without an outage. Before it asks, a manager must
look for the answer, then have a reader that did not write the question look
too. An oversized item it must split itself.

## Scope

- `.agents/docs/manager-reference.md` — § Question, three rules ahead of its
  numbered steps, since every manager about to ask reads that section:
  - SEARCH FIRST, before any `product:` or `interface:` block. Read the
    plan whole, then `git grep` the question's own terms on fresh
    `origin/main` over `docs/`, `AGENTS.md`, `.agents/docs/` and the
    folder where the repository keeps its decision records. An answer found =
    no block: record it in `## Decisions` with its path and quoted line, go
    on. None found = block, and `## Blockers` carries one line `searched:
    <terms> in <paths>: <nearest hit, why it does not answer>`. The question
    comment's evidence repeats that line. Exempt from this rule and the next:
    a § Label at merge block, and § Defect step 0's (its evidence is the
    failed reproduction).
  - SECOND READER, after the search finds nothing and before `status:
    blocked`. Write the question alone under `## Blockers` (no `searched:`
    line yet, no reasoning), then spawn `.claude/agents/challenger.md` once,
    lens `answered`, at the plan's tier and never below sonnet (no plan, as in a
    planning pass: sonnet), prompt = that
    workstream file's path and the lens. Record its findings in `## Review`
    tagged `(challenger)`. A finding is a claim: open the quoted line. It
    answers the question's own words = no block, go on as above. It names a
    route that needs no approval = take it. Neither = add `searched:`, block.
    One spawn per question. The spawn fails = say so on the `searched:` line
    and block.
  - TOO LARGE is never a block reason. No build commit on the branch yet =
    SPLIT: a plan-only pull request from the claim branch. The item's own file
    stays, narrowed to the LAST part, its `needs:` gaining the new parts it
    reads; each other part is a new plan file by `/plan`. Every `## Scope`
    and `## Acceptance` line of the original lands in exactly one part, none
    dropped or weakened. `issue:`, `requirement:`, `urgency:`,
    `## Issue remainder` and a tier no lower are carried to each part;
    `serves:` is divided, its union unchanged. Retire the workstream file
    only (no plan is deleted, so no `Outcome:`), merge under step 7, exit;
    dispatch offers the parts. Build commits already there = finish the
    coherent part and file the rest as plans in the same pull request
    (`manager.md` §2, follow-up work), under the same carry rules; its body
    says `Refs #N`.
- `.agents/docs/manager-reference.md` — § Challenge: "Challengers stay at sonnet"
  says it means the four requirement lenses.
- `.claude/agents/challenger.md` — a fifth lens, `answered`: the text is a
  workstream file and only the question under its `## Blockers` is judged. A
  finding is either a line already on the base (plan, decision record, rule)
  that answers the question's own words, or a route a rule or a command's own
  output names that needs no approval; each quoted with its path. A line that
  answers a neighbouring question is no finding. The file's opening and
  `description` say it also reads a manager's question. The four lenses a
  requirement gets stay four (§ Challenge).
- `.agents/docs/subagents.md` — the Challenge bullet: one reader per lens on a
  requirement before any plan, or one on a manager's question before it blocks.
- `.agents/harness/selftest/orchestrated.sh` — one needle per rule, read from
  § Question, and one for the `answered` lens.

## Assumptions

- A1: no rule today tells a manager to search the record before a
  `product:` or `interface:` block — evidence:
  `.agents/docs/manager-reference.md:## Question` (it asks for evidence of a
  refuted absence only) — confidence: high
- A2: no rule names a split for an oversized item — evidence: `grep -n -i
  'split\|too large' .claude/commands/manager.md
  .agents/docs/manager-reference.md` shows sub-tasks, the surveyor, a long
  run and twin parks only — confidence: high
- A3: no existing agent reads a question for its answer; the challenger is the
  nearest, taking one path and one lens — evidence:
  `.claude/agents/challenger.md:## Lenses`; the verifier and the plan-checker
  take a diff and a plan — confidence: high
- A4: keeping the original stem as the last part leaves every other plan's
  `needs:` edge true, so the manager edits no other plan — evidence:
  `.agents/docs/plans.md:file existence IS the` — confidence: high
- A5: `ci` and `finish` pass a branch that retires its workstream file while
  its plan stays in the tree — evidence: a surveyor and a planning manager
  merge plan-only today, neither with this exact shape; run both on a fixture
  branch before writing the rule — confidence: medium

## Out of scope

- `.claude/commands/manager.md`: 10274 bytes on 2026-12-21, bound 10279; its
  §3 already points every such block at § Question.
- Deferred with issue 901's resolver role, by the requester's order: that role,
  a delegation knob, a timed default answer. This plan needs none of them. The
  part left undone means `Refs`, not `Closes`, on issue 901.
- `block-recheck`: re-asking once the base changes.
- A `dispatch` flag for a block with no `searched:` line.
- The surveyor: it still never splits a plan.
- `blocked-question-has-an-item` (issue 895) and `answered-block-wakes` (issue
  896).

## Acceptance

- `sed -n '/^## Question/,/^## Label at merge/p'
  .agents/docs/manager-reference.md | grep -c 'searched:'` — 1 or more.
- Same `sed`, `grep -c 'SPLIT'` — 1 or more.
- Same `sed`, `grep -c 'SECOND READER'` — 1 or more; `grep -c 'answered'
  .claude/agents/challenger.md` — 1 or more.
- The pull request body shows two trial spawns of the `answered` lens on
  fixture workstream files: a question a rule in `.agents/docs/` answers (the
  finding quotes that rule), and one nothing answers (no finding).
- Each new selftest needle fails on the unchanged file and passes after.
- The pull request body shows A5's fixture run: `ci` and `finish` output.
- Consumer check (SHIPS): in a consumer synced to the merged head,
  `./joharness.sh ci` — `ci: pass`, and the first command prints 1 or more.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.

## Where to look

- `.agents/docs/manager-reference.md:## Question` — where the three rules go.
- `.claude/commands/manager.md:Follow-up work outliving this session` — the
  rule the mid-build case extends.
- `.agents/harness/selftest/orchestrated.sh:mgrreftext` — how the reference
  is read by needles.

## Traps

- A new `## ` section in the reference needs a `ref §` pointer in
  `manager.md` (selftest), which has no room: stay inside § Question.
- `block-recheck`, `blocked-question-has-an-item` and `answered-block-wakes`
  edit § Question and `orchestrated.sh` too: merge the base before finish;
  `clerk-verdict-per-issue`, `keeper-update-failed` and
  `successor-cover-wake` also edit `orchestrated.sh`.
- The challenger's spawn prompt stays one path and one lens
  (`.agents/docs/subagents.md`): no reasoning, no `searched:` line.
