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
next: Fix selftest_gate and selftest_only_assigns, add one case per shape
---

## Goal

The selftest fixture gate reports a failed fixture command and only that (issue 1014).

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `.agents/harness/selftest.sh:selftest_gate`, `selftest_only_assigns`.
- `.agents/harness/selftest/selftest-shards.sh:st_gate`, `st_scan`.
