---
workstream: block-recheck
status: in-progress
branch: claude/block-recheck
pr: none
plan: block-recheck
issue: 901
session: https://claude.ai/code/session_01J1YMK3eiEKXGpH335dADTM
agent: opus
updated: 2026-12-22
next: Confirm A1-A5 and run the plan-checker, then build dispatch's QUESTION RECHECK
---

## Goal

A question parked on the human can go stale: the base changes what it rests on
and nobody looks again (issue 901). Give `product:` and `interface:` blocks the
recheck a `defect:` park already gets, keyed on the files the question rests on.

## Decisions

None yet.

## Review

## Blockers

None.

## Where to look

- `joharness.sh:cmd_dispatch` — the row.
