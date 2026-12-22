---
workstream: clerk-twin-by-issue
status: in-progress
branch: manager/clerk-twin-by-issue
pr: none
plan: clerk-twin-by-issue
issue: 907
session: https://claude.ai/code/session_01J1YMK458f8FRYiKNpS5sWQ
agent: opus
updated: 2026-12-22
next: Check A1-A6, spawn the plan-checker, then build role clerk --claim
---

## Goal

Two clerk passes with no shared issue must not stop each other: a pass claims
issue numbers, and loses only those another pass holds.

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:role_twin_run`, `joharness.sh:clerk_twin_rows`, `joharness.sh:clerk_walk`.
