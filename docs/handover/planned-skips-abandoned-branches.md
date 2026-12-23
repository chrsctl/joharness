---
workstream: planned-skips-abandoned-branches
status: in-progress
branch: claude/planned-skips-abandoned-branches
pr: none
plan: planned-skips-abandoned-branches
issue: 976
session: https://claude.ai/code/session_01J1YMK4D2uc93NgetWqBcYq
agent: sonnet
updated: 2026-12-23
next: Verifier pass, then retire and merge
---

## Goal

`./joharness.sh clerk` must not list an issue as planned when its only plan
sits on an abandoned branch (#976).

## Decisions

- A1: confirmed — `git show origin/main:joharness.sh`, `clerk_issue_nums`: the
  `--no-merged` loop added every ref's commit.
- A2: confirmed — comment above `clerk_walk`: a tip past
  `JOHARNESS_CLERK_STALE_HOURS` holds nothing.
- A3: confirmed — `clerk.md` §2, newest-verdict bullet, skipped on the comment alone.
- Cases fail without the fix: old `clerk_issue_nums` in a copy, topics clerk and
  dispatch-park only, 2026-12-23: (a), (b), (e), dispatch-park red.

- Deviation from plan Scope: `planned` asks `clerk_claims_abandoned` for every
  ref, not only one that changes a plan — else an abandoned branch's inherited
  copy of a retired plan hid the issue (r3).
- Deviation from plan Scope: the verdict exception tests the merge of `PR #<M>`,
  not the stem — `NARROWER` names no stem, a stem can predate the PR (r1, r2).

## Rejected

- none yet

## Review

- r1: (verifier) verdict exception had no stem to test for a `NARROWER` comment (fixed)
- r2: (verifier) a stem already on main kept a never-landed duplicate skipped (fixed)
- r3: (verifier) abandoned branch with no plan of its own still counted (fixed)
- r4: (verifier) "Only a maintainer..." contradicted the new exception (fixed)
- r5: (verifier) re-pass: a merge titled "… (#<M>)" read as never landed (fixed)

## Blockers

None.

## Where to look

- `joharness.sh:clerk_issue_nums`, `joharness.sh:clerk_replan_nums`.
