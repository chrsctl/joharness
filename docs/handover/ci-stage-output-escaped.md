---
workstream: ci-stage-output-escaped
status: in-progress
branch: manage/ci-stage-output-escaped
pr: none
plan: ci-stage-output-escaped
issue: 1056
session: https://claude.ai/code/session_01J1YMK4nPd1ocRa2oq7WcxU
agent: sonnet
updated: 2026-12-24
next: Confirm assumptions A1-A4, build per plan Scope, add the Acceptance selftest cases
---

## Goal

Issue 1056: ci stages broken windows, churn, retro reads, graph lint, plans on
this branch and review must not print bidi or C1 bytes raw.

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:fast_lane_show` — the guard.
