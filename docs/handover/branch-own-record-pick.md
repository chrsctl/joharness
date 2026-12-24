---
workstream: branch-own-record-pick
status: in-progress
branch: claude/branch-own-record-pick
pr: none
plan: branch-own-record-pick
issue: 1046
session: https://claude.ai/code/session_01J1YMK6FVYnVp4vhpMKrJaV
agent: opus
updated: 2026-12-24
next: running 20m: ci, output in the session scratchpad; then triage the second verifier pass
---

## Goal

`review` and `feedback` read the branch's own workstream record, not another
file that sorts before it (issue 1046).

## Decisions

- A1: confirmed — the A1 case in selftest `review` is red on origin/main's
  `joharness.sh`, as is the plan-checker's scratch repo (2026-12-24).
- A2: confirmed — same two sources.
- Topological line, not date, orders two writes: `fb_last_write` refuses dates
  because a stale clone can be last.
- "Added" is read from the range's own commits, and a moved finding from its
  text: both replaced a first version, see Rejected.
- The pick is the same as origin/main's on its last 120 merged edges
  (2026-12-24, both `fb_workstream_at` run over `git log --first-parent --merges -120`).

## Rejected

- "Held" = present at the merge base: main retiring the file moves that base,
  and the inherited record then reads as the branch's.
- Git rename detection to find the old name: it pairs a file with one other, so
  a copy then delete, or a second record dropped beside it, hides the fix.

## Review

- r1: (plan-checker) no main merge base is computed in fb_workstream_at (fixed: plan Scope, `merge-base --all`)
- r2: (plan-checker) "written last" is undefined (fixed: plan Scope, topological line)
- r3: (plan-checker) "old names" has no mechanism (fixed: plan Scope)
- r4: (plan-checker) the walk is wrong only when the new name is picked, no red case covers it (fixed: plan Scope and Acceptance, a case)
- r5: (plan-checker) the inherited-only case does not say it is a guard (fixed: plan Acceptance)
- r6: (plan-checker) two Acceptance bullets name no command (no change: the first is a fixture rule, `ci` runs the second)
- r7: (plan-checker) merge-commit-finding-reads edits the same lines (no change: both scopes say `shared:`, the later one merges)
- r8: (plan-checker) upstream and clerk read the pick too (no change: both want the branch's own record, no reader wants another's)
- r9: (verifier) pass over 8e76b83f..a87ad88b: 6 findings (no change)
- r10: (verifier) an inherited record main has since retired counts as added, the branch's own debt hidden (fixed: added is read from the range's commits, rn-goneowes case)
- r11: (verifier) the same the other way, a debt not the branch's printed, stacked too (fixed: rn-gonepass case)
- r12: (verifier) a rename done as copy then delete hides the fix (fixed: moved finding found by text, rn-copy case)
- r13: (verifier) git pairs the wrong old file and the fix is hidden (fixed: rn-pair case)
- r14: (verifier) an inherited record renamed counts as added (fixed: rn-moved case)
- r15: (verifier) the 1% threshold and the finding check have no test (fixed: both removed, each half of the new check is red when cut)

## Blockers

None.

## Where to look

- `joharness.sh:fb_workstream_at` — picks the record; every reader goes through it.
- `joharness.sh:review_repass_owed` — walks for the fix commit.
