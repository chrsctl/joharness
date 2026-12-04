---
workstream: c2-run-keeps-first-list-valid
status: in-progress
branch: claude/relaxed-hamilton-gi50wb
pr: none
plan: c2-run-keeps-first-list-valid
issue: none
session: https://claude.ai/code/session_01J1YMK3k2xVqBK5y8noF6tp
agent: sonnet
updated: 2026-12-04
next: Trim SELFTEST_FIRST in c2-run.sh:c2_restrict; fixture keeps a non-empty first-list
---

## Goal

The human: "Fix bug open pr". The C2 audit runner dies with `first name not
listed` on every run since 2026-10-29; fix it per plan
`docs/plans/c2-run-keeps-first-list-valid.md`. This branch also lands the
seven other plans from the Gas City comparison.

## Decisions

- Same-session plan: built and retired on this branch, which also carries the other seven plans (plan-only files).

## Rejected

None yet.

## Review

## Blockers

None.

## Where to look

- `.agents/scripts/c2-run.sh:c2_restrict` — the trim.
