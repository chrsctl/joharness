---
workstream: retire-outcome-odd-paths
status: in-progress
branch: claude/retire-outcome-odd-paths
pr: none
plan: retire-outcome-odd-paths
issue: 1000
session: https://claude.ai/code/session_01J1YMK6HYbF9Am5V2xaHyGm
agent: sonnet
updated: 2026-12-24
next: Cases 45 and 46 are red until the hint quote and trailer value fix lands in joharness.sh; then record review, run ci, finish
---

## Goal

Plan `retire-outcome-odd-paths`: `retire outcome` judges a plan delete whatever
its file name and prints no branch file name raw.

## Decisions

- A1 confirmed — cases 42 and 44 red on unfixed code: a quoted plan name was not judged.
- A2 confirmed — case 43 red on unfixed code: code path printed with its escape byte.
- Plan list read with a NUL loop, not `grep -z`: no new GNU dependency.

## Review

## Blockers

None.

## Where to look

- `joharness.sh:lint_retire_outcome`.
