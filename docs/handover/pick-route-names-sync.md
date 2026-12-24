---
workstream: pick-route-names-sync
status: in-progress
branch: claude/pick-route-names-sync
pr: none
plan: pick-route-names-sync
issue: 1015
session: https://claude.ai/code/session_01J1YMK7FoCPfLdTppXdhnsX
agent: sonnet
updated: 2026-12-24
next: Add the sync row to consumer-repos.md § Pick route, trim to stay in bound, verify, review, PR
---

## Goal

Issue 1015: `consumer-repos.md` § Pick route does not name `JOHARNESS_SYNC`.

## Decisions

- A1: confirmed — `grep -n JOHARNESS_SYNC .agents/docs/consumer-repos.md` hits only `JOHARNESS_SYNC_ROOT`.
- A2: confirmed in effect — `wc -c` now 27359 (plan said 27410), bound 27484.

## Review

## Blockers

None.
