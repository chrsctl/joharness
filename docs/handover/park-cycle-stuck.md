---
workstream: park-cycle-stuck
status: in-progress
branch: park-cycle-stuck
pr: none
plan: park-cycle-stuck
issue: 820
session: https://claude.ai/code/session_01J1YMK6reAKWd4jz1DBgoYY
agent: opus
updated: 2026-12-04
next: Check assumptions A1-A3, run plan-checker, then build the cycle STUCK in dispatch_defect_state
---

## Goal

Issue #820: a `defect:` park whose only naming plan `needs:` the parked item
waits 72 h for STUCK. Dispatch must see the cycle at once and say so.

## Decisions

- None yet.

## Review

## Blockers

None.

## Where to look

- `joharness.sh:dispatch_defect_state` — where `DS_NAMED` is set.
