---
workstream: show-infile-text
status: in-progress
branch: manage/show-infile-text
pr: none
plan: show-infile-text
issue: 1041
session: https://claude.ai/code/session_01J1YMK3p82A6VHsesZAZt7J
agent: sonnet
updated: 2026-12-24
next: Check A1-A3 against the code, then build the guards and their selftest cases
---

## Goal

No ESC, C1 or bidi byte from inside a workstream file, or from its name, may
reach the terminal through the finding lints, `review` or `finish` (issue 1041).

## Decisions

None yet.

## Review

## Blockers

None.

## Where to look

- `joharness.sh:fast_lane_show` — the guard every surface goes through.
