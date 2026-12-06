---
workstream: shard-double-worker
status: in-progress
branch: claude/fix-863-shard-double-worker
pr: none
plan: shard-double-worker
issue: #863
session: https://claude.ai/code/session_01J1YMK5jXkRb32VRWUeQ4ge
agent: sonnet
updated: 2026-12-06
next: Read verifier findings into ## Review, fix, rerun ci and verify, then finish and merge, then comment on #862
---

## Goal

#863: on CI the dispatch unit (index 26) ran twice at once in one shard (CI job 146120818399); local ci passes.

## Decisions

- Claim via `mkdir u<i>.claim` in selftest_worker looks atomic; a 30-run stress of the real functions showed no duplicate. Cause not found yet.
- selftest.sh carries a temporary DBG line in selftest_unit (uncommitted); remove before any commit of it.

## Review

- r1: (verifier) mkdir failure other than "taken" skipped silently (fixed: returns only when the dir exists, else prints and returns 1; test added)
- r2: (verifier) first starter not a registered worker leaves the unit unsettled (wontfix: the worker claim makes it unreachable inside one run; the lock stops the corruption, the cause of #863's second starter is unfound and said so in the PR)
- r3: (verifier) rerun on a non-empty out dir skips units (no change: no caller does this; the main out dir is fresh and each fixture has its own)
- r4: (verifier) test weak on rc and done file, silent output (fixed: asserts rc 0 and done file unchanged)
- r5: (verifier) acceptance 3 unrun (fixed: ran the case against origin/main's selftest_unit, FAIL 2 runs; with the fix PASS)
