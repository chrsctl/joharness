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
next: running 20m: ci, output in the session scratchpad; then triage the verifier findings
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
- Renames pair at 1% similarity and count only when the old file held the
  finding: a rename that rewrote a short record is still found, an unrelated
  pairing is dropped.

## Rejected

## Review

- r1: (plan-checker) no main merge base is computed in fb_workstream_at (fixed: plan Scope, `merge-base --all`)
- r2: (plan-checker) "written last" is undefined (fixed: plan Scope, topological line)
- r3: (plan-checker) "old names" has no mechanism (fixed: plan Scope)
- r4: (plan-checker) the walk is wrong only when the new name is picked, no red case covers it (fixed: plan Scope and Acceptance, a case)
- r5: (plan-checker) the inherited-only case does not say it is a guard (fixed: plan Acceptance)
- r6: (plan-checker) two Acceptance bullets name no command (no change: the first is a fixture rule, `ci` runs the second)
- r7: (plan-checker) merge-commit-finding-reads edits the same lines (no change: both scopes say `shared:`, the later one merges)
- r8: (plan-checker) upstream and clerk read the pick too (no change: both want the branch's own record, no reader wants another's)

## Blockers

None.

## Where to look

- `joharness.sh:fb_workstream_at` — picks the record; every reader goes through it.
- `joharness.sh:review_repass_owed` — walks for the fix commit.
