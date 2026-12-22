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
next: Retire and open the pull request
---

## Goal

`dispatch` and `analysis` print a workstream file's `next:` whole, not cut at ` #` (issue 899).

## Decisions

- A1: confirmed — the new cases go red with `joharness.sh` reverted (`.agents/harness/selftest.sh`, 2026-12-22).
- A2: confirmed — `block_reason_ok`, `release_reason_ok`, `long_run_min` and the `defect:` cases read the opening only; `dispatch_defect_state` re-reads raw.

- Consumer check: scratch consumer via `bootstrap-consumer.sh` from this head, `./joharness.sh ci` = `ci: pass`, `dispatch` exit 0 (2026-12-22).

## Review

- r1: rescope row with no `session:` printed `next:` under `session:` (fixed: `-` placeholder, a case)
- r2: SessionStart hook still cuts `next:` at ` #` (no change: the plan's Out of scope, that session reads its file whole)
- r3: comments said the parsed `next` stops at ` #` (fixed)
- r4: (verifier) a literal `session: -` now prints no `session:` line (no change: `-` names no session)
- r5: (verifier) text after ` #`, control bytes included, now reaches the `next:` line (no change: the plan prints it as written; it stays on that line, and text before ` #` could already carry the same)
- r6: selftest once red on `c2-run: a new case reaching skip is unread`, its no-change leg failing `status is running` (wontfix: outside this item, plan selftest-bgsetup-status-flake)

## Blockers

None.

## Where to look

- `joharness.sh:gr_field_raw`
