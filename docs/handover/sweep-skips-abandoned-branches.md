---
workstream: sweep-skips-abandoned-branches
status: review
branch: claude/sweep-skips-abandoned-branches
pr: none
plan: sweep-skips-abandoned-branches
issue: 961
session: https://claude.ai/code/session_01J1YMK4Nyi5iZYd32aNjRp9
agent: sonnet
updated: 2026-12-23
next: ci, retire, PR, merge
---

## Goal

`clerk sweep` must list a retired plan's issue even when an abandoned branch still adds a plan naming it (issue 961).

## Decisions

- A1: confirmed — `clerk_replan_nums` walked every `for-each-ref --no-merged` ref, no filter.
- A2: confirmed — the comment above `clerk_walk`: a stale tip "is abandoned and holds nothing".
- A3: confirmed — `clerk-sweep.md` had no line on open pull requests; added under "Before closing".
- "Abandoned" for a clerk branch is read from `clerk_walk`'s rows, not a second copy of the age rule.
- A branch with no merge base is left to the plan read's own orphan case.
- `bash .agents/harness/selftest.sh` with `joharness.sh` reverted, 2026-12-23: 5471 passed, 2 failed (the two "listed" cases).

## Review

- r1: `clerk` still reads an issue planned only on a stale clerk branch as `planned` (wontfix: plan puts `planned` out of scope; defect #976)
- r2: a branch cut from a released one inherits its `status: abandoned` file and reads abandoned (wontfix: the plan defines it by files changed since the merge base; rare shape, open-PR line covers the close)
- r3: clerk-sweep.md said `clerk-` for `clerk-<digit>` and did not say a branch with no claim file counts (fixed)
- r4: test count named no command (fixed)
- r5: (verifier) no test that only the branch's own claim files count (fixed)
- r6: (verifier) no test that a failed claim read gives `?` (fixed)
- r7: (verifier) clerk-sweep.md wording, same as r3 (fixed)
- r8: (verifier) inherited claim files read as own (wontfix: same as r2)
- r9: (verifier) re-pass: a two-dot diff passed every case (fixed)

## Blockers

None.

## Where to look

- `joharness.sh:clerk_replan_nums` — the walk to narrow.
