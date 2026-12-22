---
workstream: clerk-twin-ends-itself
status: in-progress
branch: manager/clerk-twin-ends-itself
pr: none
plan: clerk-twin-ends-itself
issue: 907
session: https://claude.ai/code/session_01J1YMK7MmN6fU5WcUet7CzH
agent: sonnet
updated: 2026-12-22
next: build the plan's scope (role_twin_run clerk arm, clerk_walk, clerk.md §1, selftests)
---

## Goal

Issue 907 findings 2, 3: a clerk stopped by the twin check after its first
push still reads IN FLIGHT and blocks the next pass. The command that says
STOP ends the pass itself.

## Decisions

## Review

## Blockers

None.

## Where to look

- `joharness.sh:role_twin_run` — the arm to change.
- `joharness.sh:clerk_walk` — the `ended` proof.
