---
workstream: scoped-green-certifies-branch
status: in-progress
branch: manager/scoped-green-certifies-branch
pr: none
plan: scoped-green-certifies-branch
issue: none
session: https://claude.ai/code/session_01J1YMK5wcXeYPV3ZctBWbBm
agent: opus
updated: 2026-12-22
next: Confirm the plan's assumptions, run the plan-checker, then build in joharness.sh
---

## Goal

A consumer's scoped green that ran every suite the branch feeds should root
the finish loop, so a base merge touching nothing the branch feeds gets a
CATCH-UP instead of all those suites again. Loosens the merge gate; direction
approved by the human on pull request 928.

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:checks_local_check` — reads the marker.
- `joharness.sh:checks_gate` — writes the certificate.
- `joharness.sh:checks_catch_up` — reads it.
