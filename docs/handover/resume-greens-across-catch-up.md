---
workstream: resume-greens-across-catch-up
status: in-progress
branch: claude/resume-greens-across-catch-up
pr: none
plan: resume-greens-across-catch-up
issue: none
session: https://claude.ai/code/session_01J1YMK7ZFfiwUqkgbrRk29e
agent: opus
updated: 2026-12-03
next: Confirm A1, run plan-checker, then build checks_local_check carry across a CATCH-UP merge
---

## Goal

Kept greens from a timed-out local-check run survive a merge of the base that
CATCH-UP or RETEST would accept, so the hand-off fires when the base moves
during a long run.

## Decisions

- None yet.

## Rejected

- None yet.

## Review

- None yet.

## Blockers

None.

## Where to look

- `joharness.sh:checks_local_check` — the resume file and its head check.
- `joharness.sh:checks_catch_up` — the bound and the retest set.
