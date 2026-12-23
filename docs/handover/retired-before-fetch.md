---
workstream: retired-before-fetch
status: in-progress
branch: claude/retired-before-fetch
pr: none
plan: docs/plans/retired-before-fetch.md
issue: 944
session: https://claude.ai/code/session_01J1YMK4J6mYkTnVXQ8VRegw
agent: sonnet
updated: 2026-12-23
next: Merge origin/main, verifier, ci and verify, retire, PR, merge
---

## Decisions

- A1: confirmed — Retired reads `get_session`, the title and the wake's `reroot=` only; none of it comes from the fetch.
- A2: not re-taken (`list_events` of three past sessions); nothing in the change depends on it.
- The `reroot=yes` path leaves through the Retired bullet, so the bullet says it still fetches.

## Blockers

## Review

- r1: "Fetch first." in the Retired bullet reads as fetch before the title check (fixed: "That path fetches first.")
- r2: order check stayed green with the fetch inside the Retired bullet (fixed: lower bound is the bullet's end, reroot fetch pinned)
- r3: workstream `next:` stale after the code commit (fixed)
