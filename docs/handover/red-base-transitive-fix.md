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
next: Read st-red2/st-fix3 selftest logs (red needs the two spawn refutes FAIL), verifier, finish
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

- r1: (plan-checker) spawn prompt carried more than the plan path (no change: anchors pointer only; the checker judged the plan without it)
- r2: (plan-checker) A2 wrong: `dpark` holds numbers only, no plan/branch (fixed: A2 and Scope rewritten; `dpark_rows` added)
- r3: (plan-checker) Scope names one `dfix` loop, there are two (fixed: Scope names both; build changed both)
- r4: (plan-checker) "PARKED" ambiguous: one state or the four `dpark` reads; where `issue:` is read (fixed: Scope says the four states, base else branch)
- r5: (plan-checker) one park, not two, adds #M; `dhold_n` reuse would miss gx (fixed: Scope says one park suffices; closure reads `dpark_rows`)
- r6: (plan-checker) consumer Acceptance unrunnable and tests nothing (fixed: reworded; selftest is canonical-only, consumer ci is smoke)
- r7: (plan-checker) red-check Acceptance has no command or expected FAIL names (fixed: command and FAIL lines named)
- r8: (plan-checker) no two-hop or cycle case (fixed: both added to dispatch-park.sh)
- r10: new spawn asserts passed on the merge base's joharness.sh: a needle ending in $'\n' is two grep -F patterns, the empty one matching all (fixed: assert on the row line, refute HOLD there)
- r11: the same vacuous form guards two pre-existing rows, fix41 and fix6162, in dispatch-park.sh (wontfix: not this item; PR body)
- r9: (plan-checker) ci/verify Acceptance names no failure form (no change: `ci: pass` / `0 failed` are the harness's standard counted lines)

## Blockers

None.

## Where to look

- `joharness.sh:cmd_dispatch` — `dfix` loop, `dpark`, `dhold`.
