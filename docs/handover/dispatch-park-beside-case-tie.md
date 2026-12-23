---
workstream: dispatch-park-beside-case-tie
status: in-progress
branch: claude/dispatch-park-beside-case-tie
pr: none
plan: dispatch-park-beside-case-tie
issue: 997
session: https://claude.ai/code/session_01J1YMK4jzVruUHQD3AfpUVQ
agent: sonnet
updated: 2026-12-23
next: running 50m: skewed-clock runs with and without the fix; then ci, verify, verifier
---

## Goal

Plan `docs/plans/dispatch-park-beside-case-tie.md`: stop the case "a park on another issue is named beside it" flipping on a minute rollover (issue 997).

## Decisions

- A1: confirmed — `dispatch_defect_state` calls `now_s now` (joharness.sh:9828).
- The temporary skewed clock in `joharness.sh` stays uncommitted.

## Rejected

## Review

## Blockers

None.

## Where to look

- `.agents/harness/selftest/dispatch-park.sh:a park on another issue is named beside it`
