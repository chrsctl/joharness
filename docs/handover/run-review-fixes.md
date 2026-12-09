---
workstream: run-review-fixes
status: in-progress
branch: claude/eloquent-bell-bafeax
pr: none
plan: run-review-fixes
issue: none
session: https://claude.ai/code/session_01J1YMK6Xnb7nr2JfT9121bj
agent: opus
updated: 2026-12-09
next: Run ci and verify, then the verifier, then finish and the PR; then sync gx
---

## Goal

Fix what the Dec 6-9 gx runs paid for after the Dec 3-6 harness changes
(plan run-review-fixes), then sync gx, which has lagged since its update
workflow stopped running (Actions billing).

## Decisions

- Retire repair = a later commit deleting no plan carries the trailer; newest wins. Not a `retire` command: a commit is the smallest change that recovers.
- Hold fixes = every parked issue while a hold stands; it subsumes the transitive closure, so the closure loop goes.

## Review

## Blockers

None.

## Where to look

- `joharness.sh:lint_retire_outcome`, `joharness.sh:cmd_dispatch` (`dfix_n`).
