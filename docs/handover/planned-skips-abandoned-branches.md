---
workstream: planned-skips-abandoned-branches
status: in-progress
branch: claude/planned-skips-abandoned-branches
pr: none
plan: planned-skips-abandoned-branches
issue: 976
session: https://claude.ai/code/session_01J1YMK4D2uc93NgetWqBcYq
agent: sonnet
updated: 2026-12-23
next: Verifier pass, then retire and merge
---

## Goal

`./joharness.sh clerk` must not list an issue as planned when its only plan
sits on an abandoned branch (#976).

## Decisions

- A1: confirmed — `git show origin/main:joharness.sh`, `clerk_issue_nums`: the
  `--no-merged` loop added every ref's commit.
- A2: confirmed — comment above `clerk_walk`: a tip past
  `JOHARNESS_CLERK_STALE_HOURS` holds nothing.
- A3: confirmed — `clerk.md` §2, newest-verdict bullet, skipped on the comment alone.
- Cases fail without the fix: old `clerk_issue_nums` in a copy, topics clerk and
  dispatch-park only, 2026-12-23: (a), (b), (e), dispatch-park red.

## Rejected

- none yet

## Review

## Blockers

None.

## Where to look

- `joharness.sh:clerk_issue_nums`, `joharness.sh:clerk_replan_nums`.
