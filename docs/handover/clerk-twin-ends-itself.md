---
workstream: clerk-twin-ends-itself
status: in-progress
branch: manager/clerk-twin-ends-itself
pr: none
plan: clerk-twin-ends-itself
issue: 907
session: https://claude.ai/code/session_01J1YMK7MmN6fU5WcUet7CzH
agent: sonnet
updated: 2026-12-22
next: ci and verify on the merged head, then retire commit, open the pull request, finish (manager.md §4)
---

## Goal

Issue 907 findings 2, 3: a clerk stopped by the twin check after its first
push still reads IN FLIGHT and blocks the next pass. The command that says
STOP ends the pass itself.

## Decisions

- A1: confirmed — `clerk_walk` read `ended` only with a merged record (joharness.sh at a3203edf).
- A2: confirmed — `role_twin_run` clerk arm pushed nothing; scout arm retires.
- A3: confirmed — `clerk_due` and `clerk_last_read` date from the record; a twin writes none.
- `reading-budget.sh` untouched: clerk.md stays inside its bound (ci).

## Review

- r1: (verifier) clerk.md §4 parenthesis reads as the general `ended` rule (fixed)
- r2: (verifier) code commit 078b1a07 left the workstream file behind (fixed)
- r3: (verifier) no case that a missing own row pushes nothing (fixed; unreadable cadence has no own row, so the same branch)
- r4: clerk.md said every `STOP: TWIN` ended the pass; non-ending exits print it too (fixed)
- r5: `log.showSignature` text read as a `Clerk-End:` trailer (fixed)
- r6: (verifier) re-pass: "and pushes nothing" could not fail — origin never moved there (fixed: unpushed branch)
- r7: (verifier) re-pass: clerk.md said the branch still holds on any STOP without `pushed` (fixed)
- r8: (verifier) re-pass: no case failed without the r5 fix (fixed: signed-tip case)
- r9: (verifier) re-pass: the spawn prompt carried a commit range note (no change)

## Blockers

None.

## Where to look

- `joharness.sh:role_twin_run` — the arm to change.
- `joharness.sh:clerk_walk` — the `ended` proof.
