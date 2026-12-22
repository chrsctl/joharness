---
workstream: c2-run-random-label-collision
status: in-progress
branch: claude/c2-run-random-label-collision
pr: none
plan: c2-run-random-label-collision
issue: 926
session: https://claude.ai/code/session_01J1YMK43ds5pJWsiJBUoAbv
agent: sonnet
updated: 2026-12-22
next: Edit c2-run.sh stem random ($RANDOM to ${ROOT}, new label), verify, finish
---

## Goal

The `c2-run` label-differs-between-runs case must differ every time, not all but
1 run in 32768.

## Decisions

## Review

## Blockers

None.

## Where to look

- `.agents/harness/selftest/c2-run.sh` — stem `random`.
