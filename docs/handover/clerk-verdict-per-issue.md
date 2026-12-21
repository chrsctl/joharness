---
workstream: clerk-verdict-per-issue
status: in-progress
branch: clerk-verdict-per-issue
pr: none
plan: clerk-verdict-per-issue
issue: 892
session: https://claude.ai/code/session_01J1YMK5Eu4oox7iiHWyoij9
agent: sonnet
updated: 2026-12-21
next: Add the verdict-per-counted-issue rule to clerk.md §4, needle in selftest/orchestrated.sh, raise the clerk.md bound
---

## Goal

A clerk counted an issue into its batch, gave it no verdict and ended with
`clerk-noop` (issue 892, finding 1). The pass must check one verdict per
counted issue before either route ends.

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `.claude/commands/clerk.md` — §4, both routes start there.
- `.agents/harness/selftest/reading-budget.sh` — `rb_bound clerk.md`.
