---
workstream: clerk-retired-plan-issue-sweep
status: in-progress
branch: mgr/clerk-retired-plan-issue-sweep
pr: none
plan: clerk-retired-plan-issue-sweep
issue: none
session: https://claude.ai/code/session_01J1YMK6HPQdV3oJc2FoDezE
agent: sonnet
updated: 2026-12-03
next: Wait for ci+verify (was running in background); fix reds; verifier review; delete workstream+plan; PR; finish
---

## Goal

Clerk closes open issues whose plan retired, unless cited red since the merge.

## Decisions

- A1: confirmed — clerk_last_read dates the last clerk read; the walk reads only newer issues, so retired-plan issues are never re-read.
- A2: confirmed — `clerk sweep` reads the deleted plan blob at `<delete commit>^` (git show), so `issue:` survives deletion. RETIRED.md lines only carry stems; the deleted file carries the issue.

## Review

## Blockers

None.

## Where to look

- `joharness.sh:clerk_walk` — the walk the sweep joins.
