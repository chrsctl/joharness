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
next: Retire, PR, finish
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

## Review

- r1: (verifier) no case noticed the pin ceasing to work (fixed: one T12 case per topic, each red with the wrapper off)
- r2: (verifier) a plain-date clerk-noop stamp in these topics would age wrong against +%s; no case writes one (no change)
- r3: (verifier) re-pass: the T12 case passed with the wrapper off between 12:00 and 13:00 UTC (fixed: it also asserts `command -v date` is the wrapper)
- r4: (verifier) pass over 1295af3b..5d6169bd: 2 findings (no change)
- r5: (verifier) pass over 5d6169bd..871c970b: 1 finding (no change)
- r6: (verifier) a wrapper that runs but stops matching passes the pin case between 12:00 and 13:00 UTC (wontfix: needs a second break inside a one-hour window; the off-day hand run catches it)
- r7: (verifier) A1 and A3 counts predate the pin cases (wontfix: dated at their measurement; the PR body carries counts from the head)
- r8: (verifier) pass over 871c970b..045c9003: 2 findings (no change)
