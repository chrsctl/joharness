---
workstream: retired-ws-after-main-merge
status: review
branch: manage/retired-ws-after-main-merge
pr: none
plan: retired-ws-after-main-merge
issue: 1027
session: https://claude.ai/code/session_01J1YMK4Zn6JEsrK85jtMisz
agent: sonnet
updated: 2026-12-24
next: Merge origin/main, finish, open the PR with Refs #1027 and comment the undone parts
---

## Goal

A branch still answers for a retired workstream file after it merges `main` (issue 1027).

## Decisions

- A1: confirmed — the new case is red on all three lints with `joharness.sh` at 9f3fb2b3 (`./joharness.sh ci`, 2026-12-24: 5864 passed, 3 failed).
- A2: confirmed — `--full-history` alone turns them green (same command: 5869 passed, 0 failed).
- A3: confirmed — 9f3fb2b3 already holds `finding-lints-stacked-quoted` (#1033) and is red without the fix.

- `--full-history` unconditional on the one walk, as the plan's Scope says; stacked heads keep their `^main` exclusion.

- `./joharness.sh verify` is only the docker smoke test (6 passed, 2026-12-24); the selftest runs in `ci`. Two verify runs at once collide on dockerd: run one at a time.

## Review

- r1: (verifier) and /code-review: a file added and retired on a merged side branch is now listed but `lint_ws_content` reads it empty, so the three lints stay green (wontfix: plan Scope names `fin_own_ws` only; undone part of #1027)
- r2: (verifier) `lint_plans_in_diff` on a stacked merge ref now lists main's retired files (no change: their content reads empty there, nothing is held)
- r3: /code-review: `fb_workstream` and the re-pass `-S` walk lose the file the same way; pre-existing (wontfix: plan leaves other walks out, #1031)
- r4: /code-review: on a merge ref `bw_waived`, `fin_promote` and `lint_plans_in_diff` read a retired file empty; pre-existing (wontfix: outside the plan's one walk, noted on #1027)

## Blockers

None.

## Where to look

- `joharness.sh:fin_own_ws` — the walk.
