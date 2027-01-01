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

- The keeper records a digest of every head on `fleet-stop` right before it
  starts one (`keeper: heads <digest>`, a line every reader there skips). Same
  digest now, and a run begun after it and ended = nothing to read. No
  `joharness.sh` change, so three paths.
- `released` also closes PAUSED and DEFECT-BOUND. A conf change or a fix's
  merge moves a head; a pause lifted in the environment waits six hours at most.
- `time git ls-remote --heads origin` on gx, 2027-01-01: 0.4 s.
- The check is a script in `.agents/harness/` (`.agents/scripts/` never
  ships): keeper.md is read whole every hour and its byte bound stands.
- Retiring plan `keeper-skips-unchanged-drained` and `orchestrated.md`'s "one
  short orchestrator session an hour" are a fourth and fifth path: a docs pull
  request, next.

## Rejected

- Commit dates against the run's `held` record: blind to an old commit pushed
  late, a force push and a deleted head (r1).

## Review

- r1: (verifier) commit dates miss a head committed before a run and pushed during it (fixed: a digest of the heads taken before the start)
- r2: (verifier) `released` does not tell DRAINED from PAUSED or DEFECT-BOUND (wontfix: both lift by a commit or an issue update, else the six-hour bound)
- r3: (verifier) the plan goes with parts of its scope unbuilt (wontfix: a smaller mechanism reaches its goal; the orchestrated.md line is its own copy pull request)
- r4: (verifier) no case pushed an old commit late (fixed: one does, and one deletes a head)
- r5: (verifier) the gx measurement named no command (fixed)
- r6: (verifier) deleted and force-pushed heads unseen (fixed with r1)
- r7: (verifier) "skip this section, so start one" reads both ways (fixed)
- r8: (verifier) keeper.md over its 8096-byte bound (fixed: the script is its own file)
- r9: (verifier) the record needs a git identity the test supplied (fixed: the script sets one, the test removes all)
- r10: (verifier) the gx time was not reproduced on joharness, 0.65 s there (no change: another remote)

## Blockers

None.

## Where to look

- `.agents/harness/keeper-idle.sh`.
