---
workstream: dispatch-row-reads-own-claim
status: in-progress
branch: claude/dispatch-row-reads-own-claim
pr: none
plan: docs/plans/dispatch-row-reads-own-claim.md
issue: 917
session: https://claude.ai/code/session_01J1YMK54oqJGB6Um5c1GEUe
agent: sonnet
updated: 2026-12-22
next: Fix the in-flight row file pick in joharness.sh:cmd_dispatch, add the cases to dispatch-park.sh
---

## Goal

One branch can carry two workstream files; each dispatch row must read the
file that claims its own item (issue 917).

## Decisions

## Review

## Blockers

None.

## Where to look

- `joharness.sh:cmd_dispatch` — `ws=` pick in the in-flight row loop.
