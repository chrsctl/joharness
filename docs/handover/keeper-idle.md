---
workstream: keeper-idle
status: in-progress
branch: claude/festive-mccarthy-08n91v
pr: none
plan: fast
issue: none
session: https://claude.ai/code/session_01J1YMK7GLBowB5ymrVJg9fB
agent: opus
updated: 2027-01-01
next: running 60m: verifier and finish, then record the review and retire
---

## Goal

The keeper starts an orchestrator every hour on a queue nothing touched (gx
2027-01-01, one an hour, none spawned anything). The human ordered plan
`keeper-skips-unchanged-drained` built in the fast lane.

## Decisions

- No new record: `fleet-stop` already dates each run's start (`held`) and end
  (`released`). No head committed since the last ended run's start, and no
  issue or pull request updated since an hour before it = nothing to read.
  Replaces the plan's digest and its `joharness.sh` change, so three paths.
- `released` also closes PAUSED and DEFECT-BOUND. Both end by a merge, which
  moves a head; a pause lifted in the environment waits six hours at most.
- Measured on gx, 2980 heads: 2 s, 14 MB, in a throwaway bare repository.
- `orchestrated.md`'s "one short orchestrator session an hour" is a fourth
  path: its own copy pull request, next.

## Rejected

- The plan's digest of every head: needs a writer in `joharness.sh` and in RUN END.

## Review

## Blockers

None.

## Where to look

- `.claude/commands/keeper.md` § Idle.
