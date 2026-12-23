---
workstream: dispatch-park-stale81-fixture
status: in-progress
branch: claude/dispatch-park-stale81-fixture
pr: none
plan: dispatch-park-stale81-fixture
issue: 989
session: https://claude.ai/code/session_01J1YMK5zEHpLBBi7XJ15HRy
agent: sonnet
updated: 2026-12-23
next: Run verify, verifier, then finish
---

## Goal

The dispatch-park case "no RESUME for a stale fast claim a merge swept" never
writes its fixture and still passes (issue 989).

## Decisions

- A1: confirmed — `.agents/harness/selftest.sh` with the `mkdir -p` removed, scratch clone, 2026-12-23: `stale81.md: No such file or directory`.
- A2: confirmed — `JOHARNESS_SELFTEST=always ./joharness.sh ci -v`, 2026-12-23: `5700 passed, 0 failed, 1 skipped`, `ci: pass`, no such line.
- New case without the `mkdir -p` FAILS: same scratch run, `5697 passed, 1 failed, 2 skipped`, the one FAIL being it.

## Rejected

## Review

## Blockers

None.

## Where to look

- `.agents/harness/selftest/dispatch-park.sh:stale81` — the fixture.
