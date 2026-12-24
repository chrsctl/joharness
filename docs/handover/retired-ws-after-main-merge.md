---
workstream: retired-ws-after-main-merge
status: in-progress
branch: manage/retired-ws-after-main-merge
pr: none
plan: retired-ws-after-main-merge
issue: 1027
session: https://claude.ai/code/session_01J1YMK4Zn6JEsrK85jtMisz
agent: sonnet
updated: 2026-12-24
next: Read both verify runs (with and without the fix), then ci, review, verifier
---

## Goal

A branch still answers for a retired workstream file after it merges `main` (issue 1027).

## Decisions

- `--full-history` unconditional on the one walk, as the plan's Scope says; stacked heads keep their `^main` exclusion.

## Review

## Blockers

None.

## Where to look

- `joharness.sh:fin_own_ws` — the walk.
