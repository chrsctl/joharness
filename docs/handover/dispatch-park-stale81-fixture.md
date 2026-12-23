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
next: Create docs/handover before the stale81 printf and assert the claim reached origin/main
---

## Goal

The dispatch-park case "no RESUME for a stale fast claim a merge swept" never
writes its fixture and still passes (issue 989).

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `.agents/harness/selftest/dispatch-park.sh:stale81` — the fixture.
