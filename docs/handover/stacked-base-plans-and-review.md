---
workstream: stacked-base-plans-and-review
status: in-progress
branch: claude/stacked-base-plans-and-review
pr: none
plan: stacked-base-plans-and-review
issue: 1000
session: https://claude.ai/code/session_01J1YMK5TqBhcBmUv9mbCWm5
agent: sonnet
updated: 2026-12-23
next: Change lint_plans_in_diff, review_report, review_repass_owed to use lint_base_ref; add cases
---

## Goal

Issue 1000: on a stacked merge ref, `plans on this branch` and `review` still
measure against `origin/main`. See the plan.

## Decisions

- A1: confirmed — the three functions read `origin/${HANDOVER_BASE_BRANCH:-main}`.
- A2: confirmed — `lint_base_ref`, `lint_stacked_main`, `lint_merged_tree`, `lint_from_main` are on origin/main.

## Review

## Blockers

None.
