---
workstream: answered-block-wakes
status: in-progress
branch: claude/answered-block-wakes
pr: none
plan: answered-block-wakes
issue: 896
session: https://claude.ai/code/session_01J1YMK6jvLbnCNpuzsSu5HG
agent: opus
updated: 2026-12-22
next: Check A1 and A2, run the plan-checker, then build the plan's Scope
---

## Goal

Answered or stuck items never resume (issue 896): an "after those plans"
answer stays on the blocked branch, reports go to a retired orchestrator, a
session waits on a permission prompt nobody sees.

## Decisions

None yet.

## Rejected

None yet.

## Review

## Blockers

None.

## Where to look

- `joharness.sh:release_edge` — the edge that releases a block.
