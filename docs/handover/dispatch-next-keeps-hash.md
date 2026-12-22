---
workstream: dispatch-next-keeps-hash
status: in-progress
branch: claude/dispatch-next-keeps-hash
pr: none
plan: dispatch-next-keeps-hash
issue: 899
session: https://claude.ai/code/session_01J1YMK7SpiN9hHpJeaH7uJQ
agent: sonnet
updated: 2026-12-22
next: Run ci, verify, verifier; then retire and open the pull request
---

## Goal

`dispatch` and `analysis` print a workstream file's `next:` whole, not cut at ` #` (issue 899).

## Decisions

- A1: confirmed — the new cases go red with `joharness.sh` reverted (`.agents/harness/selftest.sh`, 2026-12-22).
- A2: confirmed — `block_reason_ok`, `release_reason_ok`, `long_run_min` and the `defect:` cases read the opening only; `dispatch_defect_state` re-reads raw.

## Review

- r1: rescope row with no `session:` printed `next:` under `session:` (fixed: `-` placeholder, a case)
- r2: SessionStart hook still cuts `next:` at ` #` (no change: the plan's Out of scope, that session reads its file whole)
- r3: comments said the parsed `next` stops at ` #` (fixed)

## Blockers

None.

## Where to look

- `joharness.sh:gr_field_raw`
