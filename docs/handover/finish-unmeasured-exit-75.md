---
workstream: finish-unmeasured-exit-75
status: in-progress
branch: claude/finish-unmeasured-exit-75-1796386503
pr: none
plan: finish-unmeasured-exit-75
issue: none
session: https://claude.ai/code/session_01J1YMK5v5VfqT33fHwt1gnR
agent: opus
updated: 2026-12-04
next: Research run_check, checks_gate, checks_level_end, cmd_finish; then build exit-75 UNMEASURED
---

## Goal

A failed base fetch in `finish` must not end in `finish: pass`: exit 75,
`finish: UNMEASURED`, and step 7 says 75 = retry, never merge.

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:cmd_finish` — verdict lines.
