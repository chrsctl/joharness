---
workstream: c2-run-random-label-collision
status: in-progress
branch: claude/c2-run-random-label-collision
pr: none
plan: c2-run-random-label-collision
issue: 926
session: https://claude.ai/code/session_01J1YMK43ds5pJWsiJBUoAbv
agent: sonnet
updated: 2026-12-22
next: Verify (ci, verify), review, verifier, retire, PR, merge
---

## Goal

The `c2-run` label-differs-between-runs case must differ every time, not all but
1 run in 32768.

## Decisions

- A1: confirmed — the stem's label now differs per run and equal labels were the only route to `FLIP 1` (plan's measurement).
- A2: confirmed — `ci` 2026-12-22 printed `PASS c2-run: a label that differs between the runs is unread`.
- A3: refuted as evidence — no output was kept; a later red is a new report.

## Review

- r1: the last-line check also passes if the case FAILs with the fix; assert the row reads PASS MISSING new (fixed)
- r2: stem is still named `random` though the label no longer is (wontfix: the plan keeps the stem name)

## Blockers

None.

## Where to look

- `.agents/harness/selftest/c2-run.sh` — stem `random`.
