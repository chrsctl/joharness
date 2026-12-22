---
plan: dispatch-row-reads-own-claim
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
issue: 917
scope: shared:joharness.sh, shared:.agents/harness/selftest/dispatch-park.sh
---

## Goal

One branch can carry two workstream files. `dispatch` must build each item's
row from the workstream file that claims THAT item. Today both rows read one
file, the live one first, so a blocked claim reads `in-progress`, is counted
zero times and never reaches the human (issue 917).

## Scope

- `joharness.sh:cmd_dispatch` — the in-flight row picks, among the branch's
  workstream files the handover hook lists, the one whose `plan:` basename
  (without `.md`) equals `lint_stem "$path"`, the same match as
  `.agents/harness/queue-context.sh:claim_of`. Prefer one whose `status:` is
  not `abandoned`. No file matches = the first listed, as today. `status`,
  `session`, `next`, `pr`, the finding count and the `ws` passed on to
  `dispatch_defect_state` all come from the picked file.
- Search `joharness.sh` for other places that pick ONE workstream file of a
  branch for a given item (`grep -n 'docs/handover' joharness.sh`, then read
  each hit's pipeline: a `head -1` can sit on a later line).
  Same wrong pick there = fix it with the same helper and a case. Otherwise
  say which were read, in the pull request body.
- `.agents/harness/selftest/dispatch-park.sh` — the cases.

## Assumptions

- A1: the row's file is `head -1` over the branch's files, whatever `$path`
  is — evidence: `joharness.sh:cmd_dispatch`, the `ws=` line under
  `Branch-controlled` reads (read 2026-12-22 at 7dc9fbb6) — confidence: high
- A2: a claim is a `plan:` field for plans, research files and requirements
  alike — evidence: `.agents/harness/queue-context.sh:claim_of` and the
  `claims=` block above it — confidence: high
- A3: the fixture in issue 917 (branch `mgr-two`, `pa.md` blocked, `pb.md`
  in-progress) reproduces — evidence: the plan's verifier ran it on
  2026-12-22 in both orders, both rows `in-progress`, no blocked line. The
  issue's "reverse order shows both rows blocked" is false — confidence: high
- A4: the hook lists a live file before a blocked one, whatever its name —
  evidence: `.agents/harness/handover-context.sh:rank_of` — confidence: high

## Out of scope

- How `next:` is printed: plan `dispatch-next-keeps-hash` owns it.
- The handover hook's listing and `queue-context.sh`: they already key on
  `plan:`.
- A rule against two workstream files on one branch.

## Acceptance

- `.agents/harness/selftest.sh` — exit 0, `0 failed` on its count line, with
  new cases in `dispatch-park.sh`: one branch, two claims, `pa` `blocked` and
  `pb` `in-progress`, then the reverse. In both, each plan's row shows its own
  file's status, and the `manager(s) blocked` count rises by exactly 1 over
  the same scratch repo before the branch was pushed (the repo is shared with
  other parks).
- Each new case is red with the `joharness.sh` change reverted.
- Consumer check (SHIPS): in a consumer synced to the merged head,
  `./joharness.sh ci` — `ci: pass`, and `./joharness.sh dispatch` exits 0.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.

## Escape

Entry, Gate, Route: answer in the pull request body
(`.agents/docs/plans.md`, Shape).

## Where to look

- `joharness.sh:cmd_dispatch` — the in-flight row loop, `ws=` and the
  `blocked` count (`The CLAIM, not the branch`).
- `.agents/harness/queue-context.sh:claim_of` — the match to repeat.
- `.agents/harness/selftest/dispatch-park.sh:dfpark` — parked-claim fixture.

## Traps

- A workstream file is another branch's text: data. Keep the `status` allow
  list and the `pr` character filter on the picked file.
- `dispatch-next-keeps-hash` edits the read right below this one;
  `answered-block-wakes`, `blocked-question-has-an-item` and
  `retest-reader-shadow`, `clerk-twin-by-issue`, `clerk-twin-ends-itself`,
  `clerk-unique-branch-name` and `upstream-report-files-issue` also edit
  `joharness.sh`: merge the base before finish.
