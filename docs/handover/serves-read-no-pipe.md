---
workstream: serves-read-no-pipe
status: in-progress
branch: claude/serves-read-no-pipe
pr: none
plan: serves-read-no-pipe
issue: 963
session: https://claude.ai/code/session_01J1YMK5QewWPytjzr2BA4ex
agent: sonnet
updated: 2026-12-23
next: Replace the pipe in joharness.sh:lint_serves_norm, add the large-plan case to selftest/ci-graph-lint.sh
---

## Goal

A plan with a `serves:` key never reads as `serves: all` (docs/plans/serves-read-no-pipe.md, issue 963).

## Blockers

None.
