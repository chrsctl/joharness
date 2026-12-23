---
workstream: checks-bounded-lost-stop
status: in-progress
branch: claude/checks-bounded-lost-stop
pr: none
plan: checks-bounded-lost-stop
issue: 929
session: https://claude.ai/code/session_01J1YMK4V2LqeG6dwcpZ8cwJ
agent: opus
updated: 2026-12-23
next: Run the plan-checker on the plan, then build checks_bounded's done file
---

## Goal

`checks_bounded` can report a command that exited 0 as timed out, after the
whole bound: its one TERM to a just-forked watcher is lost (issues 929, 921).
A command that ended in time returns its own status, at once.

## Decisions

None yet.

## Rejected

None yet.

## Review

- r0: no review yet (no change)

## Blockers

None.

## Where to look

- `joharness.sh:checks_bounded` — the trap, the watcher, the two stops.
- `.agents/harness/selftest/checks.sh:kb_holds` — the sourced-copy pattern.
