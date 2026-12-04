---
workstream: role-start-stale-base-and-shallow-stop
status: in-progress
branch: manager/role-start-stale-base
pr: none
plan: role-start-stale-base-and-shallow-stop
issue: none
session: https://claude.ai/code/session_01J1YMK6fPEnT5XfBUGgTb49
agent: sonnet
updated: 2026-12-03
next: ci, retire commit, PR, finish
---

## Goal

Settle docs/research/role-start-stale-base-and-shallow-stop.md and graduate the answer.

## Decisions

- Settled YES (F1, F3 confirmed in code at origin/main). Graduated: manager.md §0.1 exception + orchestrated.md Start state; code half filed as plan role-start-repair-in-code.

## Review

- r1: (verifier) §0.1 fetch unbounded, no clean-tree test (fixed: timeout 120 + git status --porcelain)
- r2: (verifier) orchestrated.md named non-existent role_prelude (fixed: cmd_role)
- r3: (verifier) plan scope listed clerk.md, line-number anchors, unshallow for all roles (fixed)
- r4: (verifier) hardcoded main in fetch (wontfix: manager.md is main-only; consumer base is the plan's cmd_authority fix)
- r5: (verifier) trimmed 'Never end a turn' wording (wontfix: size bound; meaning kept)

## Blockers

None.

## Where to look

- `docs/research/role-start-stale-base-and-shallow-stop.md` — the item.
