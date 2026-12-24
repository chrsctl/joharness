---
workstream: selftest-gate-shapes
status: in-progress
branch: claude/selftest-gate-shapes
pr: none
plan: selftest-gate-shapes
issue: 1014
session: https://claude.ai/code/session_01J1YMK6BXRsycfq6A42vMDs
agent: sonnet
updated: 2026-12-24
next: Verifier pass, then retire and open the pull request
---

## Goal

The selftest fixture gate reports a failed fixture command and only that (issue 1014).

## Decisions

- A1: confirmed — new `st-partial` case is green (run not red) on origin/main's selftest.sh, red with the fix (run 2026-12-24, topic list cut to selftest-shards).
- A2: confirmed — same run, `st-heredoc`.
- A3: confirmed — same run, the `case` line added to `st-meant` reds on origin/main.
- Gate pattern is no longer anchored at line start; it needs `: line <digit>` after the script path, so output merely naming a file does not match.
- A `case` marker left open at the end of a word = command (FAIL printed), never silent.

## Rejected

## Review

## Blockers

None.

## Where to look

- `.agents/harness/selftest.sh:selftest_gate`, `selftest_only_assigns`.
- `.agents/harness/selftest/selftest-shards.sh:st_gate`, `st_scan`.
