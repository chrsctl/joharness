---
workstream: verifier-spawn-long-run
status: in-progress
branch: manage/verifier-spawn-long-run
pr: none
plan: verifier-spawn-long-run
issue: none
session: https://claude.ai/code/session_01J1YMK7QGgUXN57b827iqV3
agent: sonnet
updated: 2026-12-30
next: Add the long-run line under `verifier: spawn` in joharness.sh, with its selftest case
---

## Goal

Plan docs/plans/verifier-spawn-long-run.md: a manager must not be killed as
stalled while its verifier runs.

## Decisions

## Review

## Blockers

None.

## Where to look

- `joharness.sh:review_recipe` — the review stage the verifier line sits in.
