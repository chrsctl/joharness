---
workstream: gate-output-escaped
status: in-progress
branch: claude/gate-output-escaped
pr: none
plan: gate-output-escaped
issue: 1050
session: https://claude.ai/code/session_01J1YMK68UsvReS5YNyhQh9V
agent: sonnet
updated: 2026-12-24
next: Escape the three readers (checks paths, fb_report_path, lone C1 byte in fast_lane_show), add cases, ci + verify
---

## Goal

Bidi and C1 bytes still reach the terminal through local-mode `finish` paths,
`feedback` text and paths, and a lone C1 byte in `fast_lane_show` (issue 1050).

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:fast_lane_show` — the one guard.
