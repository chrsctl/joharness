---
workstream: retest-reader-shadow
status: in-progress
branch: manager/retest-reader-shadow
pr: none
plan: retest-reader-shadow
issue: 898
session: https://claude.ai/code/session_01J1YMK7XJLtivS58mf1mLVv
agent: opus
updated: 2026-12-22
next: Read the anchors, settle A1-A4, run the plan-checker, then build
---

## Goal

Measure, in shadow only, whether a reader of a retest's actual hunks would
rightly say which suites need a rerun (issue 898). `finish` acts as today.

## Decisions

None yet.

## Rejected

None yet.

## Review

## Blockers

None.

## Where to look

- `joharness.sh:checks_catch_up` — the retest set the shadow records.
