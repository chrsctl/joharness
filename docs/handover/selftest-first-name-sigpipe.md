---
workstream: selftest-first-name-sigpipe
status: in-progress
branch: claude/selftest-first-name-sigpipe
pr: none
plan: selftest-first-name-sigpipe
issue: 903
session: https://claude.ai/code/session_01J1YMK3LZL1ZK3xVNCbL4ra
agent: sonnet
updated: 2026-12-22
next: Record ci, verify and reviews, then finish
---

## Goal

Plan selftest-first-name-sigpipe (issue 903): `ci` goes red under load with
`first name not listed` for a listed topic; the answer must not depend on timing.

## Decisions

- A1: confirmed — `grep -c '| *grep -q' .agents/harness/selftest.sh` on origin/main printed 2 (2026-12-22); 0 after the fix.
- A2: confirmed — `strace -f -e trace=write bash -c 'printf "%s\n" aa bb cc'` shows one write per line; 8 parallel 40 s loops of the piped form on a 60-name list: 10 to 22 failures per about 10,400 runs each (2026-12-22).
- New case run against origin/main's loops: `./joharness.sh ci` red, only that case (5170 passed, 1 failed, 1 skipped; 2026-12-22).

## Rejected

## Review

## Blockers

None.

## Where to look

- `.agents/harness/selftest.sh:selftest_first_problems`
- `.agents/harness/selftest/selftest-shards.sh:The two FATAL halves`
