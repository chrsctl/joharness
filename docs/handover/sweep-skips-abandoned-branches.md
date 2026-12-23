---
workstream: sweep-skips-abandoned-branches
status: in-progress
branch: claude/sweep-skips-abandoned-branches
pr: none
plan: sweep-skips-abandoned-branches
issue: 961
session: https://claude.ai/code/session_01J1YMK4Nyi5iZYd32aNjRp9
agent: sonnet
updated: 2026-12-23
next: Edge review, verify, finish
---

## Goal

`clerk sweep` must list a retired plan's issue even when an abandoned branch still adds a plan naming it (issue 961).

## Decisions

- A1: confirmed — `clerk_replan_nums` walked every `for-each-ref --no-merged` ref, no filter.
- A2: confirmed — the comment above `clerk_walk`: a stale tip "is abandoned and holds nothing".
- A3: confirmed — `clerk-sweep.md` had no line on open pull requests; added under "Before closing".
- "Abandoned" for a clerk branch is read from `clerk_walk`'s rows, not a second copy of the age rule.
- A branch with no merge base is left to the plan read's own orphan case.
- With `joharness.sh` reverted, the full selftest ran 2026-12-23: 5471 passed, 2 failed (the two "listed" cases).

## Review

## Blockers

None.

## Where to look

- `joharness.sh:clerk_replan_nums` — the walk to narrow.
