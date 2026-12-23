---
workstream: finish-map-pipe
status: in-progress
branch: claude/finish-map-pipe-985
pr: none
plan: finish-map-pipe
issue: 985
session: https://claude.ai/code/session_01J1YMK4cVJTSGMVQ3HVcdtd
agent: sonnet
updated: 2026-12-23
next: Fix joharness.sh:finish_map symbol test, add big-file case in selftest/map.sh
---

## Goal

`finish` must fail a branch that broke a `file:symbol` map reference when the
file is large (issue 985).

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:finish_map` — the `broken*` arm.
