---
workstream: selftest-bg-status-race
status: in-progress
branch: claude/selftest-bg-status-race
pr: none
plan: selftest-bg-status-race
issue: 843
session: https://claude.ai/code/session_01J1YMK6iwJTKA3htdGa6L6Z
agent: sonnet
updated: 2026-12-04
next: Edit selftest.sh bg block (STUB_SLEEP=8 on session-start, -lt 5), verify, finish
---

## Goal

Fix flaky `status is running` selftest case (#843).

## Decisions

- A1: confirmed — heredoc stub sleeps `${STUB_SLEEP:-3}` (selftest.sh:486).
- A2: confirmed — status read follows session-start with no bound on the gap (selftest.sh:510).
- A3: confirmed — `-lt 3` at selftest.sh:508.

## Review

- r1: branch behind origin/main (verifier) (fixed: merged origin/main in)
- r2: edge review: change is 2 lines, bgjo untouched, later STUB_SLEEP=0 call intact (no change)

## Blockers

None.

## Where to look

- `.agents/harness/selftest.sh:bgjo` — do not set STUB_SLEEP inside it.
