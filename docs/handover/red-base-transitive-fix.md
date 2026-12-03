---
workstream: red-base-transitive-fix
status: in-progress
branch: claude/red-base-transitive-fix
pr: none
plan: red-base-transitive-fix
issue: none
session: https://claude.ai/code/session_01J1YMK4b9C7pCMgK9hxe7iz
agent: opus
updated: 2026-12-03
next: Confirm A1/A2 against cmd_dispatch, then build the dfix closure
---

## Goal

Under `HOLD — red base: #N`, a fix plan for an issue a red-base fix's manager
is parked on (transitively) must spawn too, not wait behind the fix that
waits on it.

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:cmd_dispatch` — `dfix` loop, `dpark`, `dhold`.
