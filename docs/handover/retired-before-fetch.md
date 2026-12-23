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
next: ci and verify, retire, PR, merge
---

## Decisions

- A1: confirmed — Retired reads `get_session`, the title and the wake's `reroot=` only; none of it comes from the fetch.
- A2: not re-taken (`list_events` of three past sessions); nothing in the change depends on it.
- § REROOT fetches nothing, so a `reroot=yes` wake skips only the title check, takes the fetch and wake fields, then leaves.

## Blockers

## Review

- r1: "Fetch first." in the Retired bullet reads as fetch before the title check (fixed: "That path fetches first.")
- r2: order check stayed green with the fetch inside the Retired bullet (fixed: lower bound is the bullet's end, reroot fetch pinned)
- r3: workstream `next:` stale after the code commit (fixed)
- r4: (verifier) `reroot=yes` path lost the fetch, `pass=` and `harness=` (fixed: it leaves for § REROOT after them)
- r5: (verifier) "That path fetches first." was false (fixed: sentence removed)
- r6: (verifier) the reroot assertion pinned that false sentence (fixed: position fetch < § REROOT)
- r7: (verifier) order check green with the "Not retired:" gate deleted (fixed: gate pinned)
- r8: (verifier) "never the rest here" covered all of Pass entry, which § REROOT returns into (fixed: "go on only as it says")
- r9: (verifier) fields could move after the § REROOT exit unseen (fixed: position fetch < fields < § REROOT)
- r10: issue 944 r1 and r2 not built (wontfix: plan Out of scope, the clerk judged neither a defect; #944)
- r11: (verifier) pass over 5f2997d2..2abeef68: 2 findings, r8 and r9 (no change)
