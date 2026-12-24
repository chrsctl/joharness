---
workstream: pick-route-names-sync
status: in-progress
branch: claude/pick-route-names-sync
pr: 1034
plan: pick-route-names-sync
issue: 1015
session: https://claude.ai/code/session_01J1YMK7FoCPfLdTppXdhnsX
agent: sonnet
updated: 2026-12-24
next: Run ci, verify, verifier review, then PR and merge
---

## Goal

Issue 1015: `consumer-repos.md` § Pick route does not name `JOHARNESS_SYNC`.

## Decisions

- A1: confirmed — `grep -n JOHARNESS_SYNC .agents/docs/consumer-repos.md` hits only `JOHARNESS_SYNC_ROOT`.
- A2: confirmed in effect — `wc -c` 27359 at merge base ee7ff0aa, 2026-12-24 (plan said 27410), bound 27484.

## Review

- r1: (verifier) A2 line called the pre-edit size current and undated (fixed)
- r2: code-review high: "else off" in the new row did not say what else covers (fixed)
- r3: (verifier) pass over ee7ff0aa..89dc4418: 1 finding (no change)
- r4: (verifier) pass over 89dc4418..fa17b51c: 0 findings (no change)

## Blockers

None.
