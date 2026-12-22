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
next: Build the plan: here-strings in selftest_first_problems, one shards case
---

## Goal

Plan selftest-first-name-sigpipe (issue 903): `ci` goes red under load with
`first name not listed` for a listed topic; the answer must not depend on timing.

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `.agents/harness/selftest.sh:selftest_first_problems`
- `.agents/harness/selftest/selftest-shards.sh:The two FATAL halves`
