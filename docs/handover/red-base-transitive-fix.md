---
workstream: red-base-transitive-fix
status: in-progress
branch: claude/red-base-transitive-fix
pr: none
plan: red-base-transitive-fix
issue: none
session: https://claude.ai/code/session_01J1YMK4b9C7pCMgK9hxe7iz
agent: opus
updated: 2026-12-03
next: Selftest, red check on merge-base joharness.sh, plan-checker, verifier, finish
---

## Goal

Under `HOLD — red base: #N`, a fix plan for an issue a red-base fix's manager
is parked on (transitively) must spawn too, not wait behind the fix that
waits on it.

## Decisions

- A1: confirmed — the `dfix` loops in `cmd_dispatch` test `plan_names_issue` against `dhold_n` only.
- A2: refuted in part — `dpark` holds issue numbers alone; the parked claim's plan path and branch live only in the loop. Added `dpark_rows` (`<n>\t<plan>\t<branch>`) beside it, same states (PARKED, UNPLANNED, STUCK, RECHECK).
- The closure (`dfix_n`) replaces `dhold_n` only in the fix tests; the HOLD text and DEFECT-BOUND keep naming the red base itself. A parked plan is read on the base, else on its own branch.

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:cmd_dispatch` — `dfix` loop, `dpark`, `dhold`.
