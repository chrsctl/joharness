---
workstream: role-start-repair-in-code
status: in-progress
branch: manager/role-start-repair-in-code
pr: none
plan: role-start-repair-in-code
issue: none
session: https://claude.ai/code/session_01J1YMK6oFGCsyrryMUim8Ws
agent: sonnet
updated: 2026-12-04
next: Wait for ci and verify results, confirm new selftest cases fail on origin/main, review, retire, PR
---

## Goal

Plan docs/plans/role-start-repair-in-code.md: the code repairs start-state facts itself.

## Decisions

- A1: confirmed — cmd_authority has no fetch (read above).
- A2: confirmed — cmd_role unshallows only on UNVERIFIED + "shallow clone".

## Review

## Blockers

None.

## Where to look

- `joharness.sh:cmd_authority`, `joharness.sh:cmd_role`
