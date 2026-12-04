---
workstream: c2-run-keeps-first-list-valid
status: review
branch: claude/relaxed-hamilton-gi50wb
pr: none
plan: c2-run-keeps-first-list-valid
issue: none
session: https://claude.ai/code/session_01J1YMK3k2xVqBK5y8noF6tp
agent: sonnet
updated: 2026-12-04
next: Open the pull request, finish, merge
---

## Goal

The human: "Fix bug open pr". The C2 audit runner dies with `first name not
listed` on every run since 2026-10-29; fix it per plan
`docs/plans/c2-run-keeps-first-list-valid.md`. This branch also lands the
seven other plans from the Gas City comparison.

## Decisions

- Same-session plan: built and retired on this branch, which also carries the other seven plans (plan-only files).
- A1 confirmed: base runs die at `selftest_first_problems`; A2, A3, A4 confirmed by reading `c2_restrict`, the fixture awk, and the comment above `SELFTEST_FIRST=(`.
- Measured 2026-12-04 here: `.agents/harness/selftest.sh` with the fix 4625 passed, 0 failed, 1 skipped; with the base `c2-run.sh` 4612 passed, 13 failed, all `c2-run:` cases, among them "a first-listed topic outside a run's sample never kills it" and "a fix with a new case flips".
- `.agents/scripts/c2-run.sh role-start-repair-in-code` (2026-12-04): `FLIP 3`, no `first name not listed` line (conduct-log had NO EVIDENCE for it).

## Rejected

None yet.

## Review

- r1: (verifier) the new case greps every stem's `.out`, so an empty out dir passes it vacuously (no change: the neighbouring `c2r_line` cases red in that state)
- r2: (verifier) a one-line `SELFTEST_FIRST=()` would make the awk skip to the next column-0 `)` (no change: same as the two existing arrays; the real file is multi-line)
- r3: edge review of the diff, sonnet depth: clean, no further finding (no change)

## Blockers

None.

## Where to look

- `.agents/scripts/c2-run.sh:c2_restrict` — the trim.
