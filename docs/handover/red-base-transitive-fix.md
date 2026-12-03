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
next: Read final selftest, ci, verify logs (scratchpad st-final, ci, verify); topic: head 293/0, mutant 9fd6a2d red on fix46; then retire, PR, finish
---

## Goal

Under `HOLD — red base: #N`, a fix plan for an issue a red-base fix's manager
is parked on (transitively) must spawn too, not wait behind the fix that
waits on it.

## Decisions

- A1: confirmed — the `dfix` loops in `cmd_dispatch` test `plan_names_issue` against `dhold_n` only.
- A2: refuted in part — `dpark` holds issue numbers alone; the parked claim's plan path lives only in the loop. Added `dpark_rows` (`<n>\t<plan>`) beside it, same states (PARKED, UNPLANNED, STUCK, RECHECK).
- The closure (`dfix_n`) replaces `dhold_n` only in the fix tests; the HOLD text and DEFECT-BOUND keep naming the red base itself. A parked plan is read on the base only (r16, r17).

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
- r12: (verifier) spawn prompt carried focus text and a diff command beyond tier/branch/sha/stem (no change: noted; the verifier judged without it)
- r13: (verifier) tree moved during review (f565b839) (no change: noted; that commit is r10's fix, reviewed by its red run)
- r14: (verifier) spawn asserts vacuous, pass on the base (fixed: r10, f565b839; base run 2 failed)
- r15: (verifier) no case tells the closure from "every parked issue is a fix" (fixed: dh-np, a non-fix park on #46, keeps fix46 held)
- r16: (verifier) branch-read arm never exercised (fixed: arm removed — the queue lists base plans only (`queue-context.sh:queue_files` at the base ref), so a claimed row's plan is always on the base; the closure reads the base, as the fix rows do)
- r17: (verifier) base-or-branch read lets a branch edit of a base plan widen the closure (fixed: base read only; dh-np case: its branch edits dh-np to name #41, fix46 stays held)
- r18: (verifier) cycle case can hang rather than fail (fixed: dispatch run under timeout 120)
- r9: (plan-checker) ci/verify Acceptance names no failure form (no change: `ci: pass` / `0 failed` are the harness's standard counted lines)

## Blockers

None.

## Where to look

- `joharness.sh:cmd_dispatch` — `dfix` loop, `dpark`, `dhold`.
