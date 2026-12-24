---
workstream: branch-own-record-pick
status: in-progress
branch: claude/branch-own-record-pick
pr: none
plan: branch-own-record-pick
issue: 1046
session: https://claude.ai/code/session_01J1YMK6FVYnVp4vhpMKrJaV
agent: opus
updated: 2026-12-24
next: Run the plan-checker on the plan, then change joharness.sh:fb_workstream_at's pick order
---

## Goal

`review` and `feedback` read the branch's own workstream record, not another
file that sorts before it (issue 1046).

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:fb_workstream_at` — picks the record; every reader goes through it.
- `joharness.sh:review_repass_owed` — walks for the fix commit.
