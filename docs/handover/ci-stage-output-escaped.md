---
workstream: ci-stage-output-escaped
status: in-progress
branch: manage/ci-stage-output-escaped
pr: none
plan: ci-stage-output-escaped
issue: 1056
session: https://claude.ai/code/session_01J1YMK4nPd1ocRa2oq7WcxU
agent: sonnet
updated: 2026-12-24
next: Verify ci and verify, verifier review, then PR and merge
---

## Goal

Issue 1056: ci stages broken windows, churn, retro reads, graph lint, plans on
this branch and review must not print bidi or C1 bytes raw.

## Decisions

- A1: confirmed — bidi cases in broken-windows, ci-churn, retro are red with HEAD's joharness.sh.
- A2: confirmed — review and graph lint symlink cases red with HEAD's joharness.sh.
- A3: confirmed — `?.md` graph lint assertions pass without the fix.
- A4: confirmed — same run, all four node directories in one fixture.
- Plans on this branch never lists a dangling plan (`plans_in_diff` needs `-f`), so
  no `?.md` there for it: the case adds a regular C1-named plan so the section prints.

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:fast_lane_show` — the guard.
