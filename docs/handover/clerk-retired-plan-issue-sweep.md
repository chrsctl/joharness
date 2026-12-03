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
next: Confirm ci2 green; delete workstream+plan; PR; finish
---

## Goal

Clerk closes open issues whose plan retired, unless cited red since the merge.

## Decisions

- A1: confirmed — clerk_last_read dates the last clerk read; the walk reads only newer issues, so retired-plan issues are never re-read.
- A2: confirmed — `clerk sweep` reads the deleted plan blob at `<delete commit>^` (git show), so `issue:` survives deletion. RETIRED.md lines only carry stems; the deleted file carries the issue.

## Review

- r1: live-plan check read only the base branch (verifier) (fixed: `all` scope)
- r2: direct-commit deletion named an unrelated later merge (verifier) (fixed: merge must contain the commit)
- r3: several plans for one issue gave several rows (verifier) (fixed: newest retire, one row)
- r4: selftest lacked cases for those; first refute case proves nothing on base (verifier) (fixed: cases added; the positive cases fail on base)
- r5: closed issues not filtered by listing (verifier) (no change: session's issue_read filters, doc says so)

## Blockers

None.

## Where to look

- `joharness.sh:clerk_walk` — the walk the sweep joins.
