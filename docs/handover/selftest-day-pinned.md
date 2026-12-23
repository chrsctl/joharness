---
workstream: selftest-day-pinned
status: in-progress
branch: claude/selftest-day-pinned
pr: none
plan: selftest-day-pinned
issue: 955
session: https://claude.ai/code/session_01J1YMK7jS6QHdPjb5CqXyRR
agent: sonnet
updated: 2026-12-23
next: Run ci and verify, verifier, then finish
---

## Goal

ci must not red because a run crossed UTC midnight (issue 955).

## Decisions

- A1: confirmed — wrapper off, pin moved: 21 (-3 d) / 17 (+3 d) role cases red.
- A2: confirmed — same run: both htoday cases red at -3 d and +3 d.
- A3: confirmed — pin at -3 d and +3 d: role 159/0, release-halt 51/0.
- Time of day is noon + elapsed, not the plan's `now % 86400`: that wraps at
  midnight and reverses clerk branch names' %H%M%S order.
- Built without workers: two files, one identical block.
