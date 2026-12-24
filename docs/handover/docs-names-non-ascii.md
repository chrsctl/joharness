---
workstream: docs-names-non-ascii
status: in-progress
branch: manage/docs-names-non-ascii
pr: none
plan: docs-names-non-ascii
issue: 1053
session: https://claude.ai/code/session_01J1YMK75Tq2VmKr9LKBmWDB
agent: sonnet
updated: 2026-12-24
next: Verify assumptions A1-A6, then build per plan Scope with a failing test per Acceptance case
---

## Goal

Plan docs-names-non-ascii: non-ASCII and non-UTF-8 names under docs/ read and printed correctly.

## Decisions

- A1-A6 confirmed or acted on: A1 A2 A5 by the new release and ci-graph-lint cases, A3 by `printf "a\377.md\n" | LC_ALL=C.UTF-8 grep -E "\.md$"` (binary file matches, 2026-12-24), A4 by the retro case, A6 not re-run (no code depends on it).
- queue-context.sh queue_files greps also run under LC_ALL=C: the 0x9B acceptance case needs the name listed.

## Review

## Blockers

None.

## Where to look

- joharness.sh:release_report
