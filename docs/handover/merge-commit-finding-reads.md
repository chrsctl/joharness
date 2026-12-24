---
workstream: merge-commit-finding-reads
status: in-progress
branch: manage/merge-commit-finding-reads
pr: none
plan: merge-commit-finding-reads
issue: 1040
session: https://claude.ai/code/session_01J1YMK4HJeCG1k9FdqnUYyf
agent: opus
updated: 2026-12-24
next: Check the plan's assumptions against the merged re-pass code, run the plan-checker, then build
---

## Goal

A workstream file first added in a merge commit is the branch's own: the
verifier-tag gate and the re-pass must read it (issue 1040, points r3 and r5).

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:lint_ws_in_diff`, `joharness.sh:fb_workstream_at`,
  `joharness.sh:review_repass_owed`, `joharness.sh:fin_own_ws`.
