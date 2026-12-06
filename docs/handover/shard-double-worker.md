---
workstream: shard-double-worker
status: in-progress
branch: claude/fix-863-shard-double-worker
pr: none
plan: none
issue: #863
session: https://claude.ai/code/session_01J1YMK5jXkRb32VRWUeQ4ge
agent: sonnet
updated: 2026-12-06
next: Read the DBG start log of the instrumented 4-worker selftest run, find how unit 26 (dispatch) starts twice, then plan, test, fix
---

## Goal

#863: on CI the dispatch unit (index 26) ran twice at once in one shard (CI job 146120818399); local ci passes.

## Decisions

- Claim via `mkdir u<i>.claim` in selftest_worker looks atomic; a 30-run stress of the real functions showed no duplicate. Cause not found yet.
- selftest.sh carries a temporary DBG line in selftest_unit (uncommitted); remove before any commit of it.
