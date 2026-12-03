---
workstream: local-check-keeps-greens
status: in-progress
branch: claude/local-check-keeps-greens
pr: none
plan: local-check-keeps-greens
issue: none
session: https://claude.ai/code/session_01J1YMK5BySwrYwuHcPDFyBP
agent: opus
updated: 2026-12-03
next: Confirm assumptions A1/A2, run plan-checker, then build the timeout hand-off in checks_local_check
---

## Goal

A timed-out local-check with no red hands its green units to the next run on
the same head, so `finish` does not re-run suites that already passed.

## Decisions

- None yet.

## Rejected

- None yet.

## Review

- None yet.

## Blockers

None.

## Where to look

- `joharness.sh:checks_local_check` — timeout branch and RETEST hand-off.
