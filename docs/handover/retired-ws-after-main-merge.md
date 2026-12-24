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
next: Read ci logs (unfixed tree must red on the new case), then review and verifier, finish
---

## Goal

A branch still answers for a retired workstream file after it merges `main` (issue 1027).

## Decisions

- `--full-history` unconditional on the one walk, as the plan's Scope says; stacked heads keep their `^main` exclusion.

- `./joharness.sh verify` is only the docker smoke test (6 passed, 2026-12-24); the selftest runs in `ci`. Two verify runs at once collide on dockerd: run one at a time.

## Review

## Blockers

None.

## Where to look

- `joharness.sh:fin_own_ws` — the walk.
