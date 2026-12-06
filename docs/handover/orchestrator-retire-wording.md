---
workstream: orchestrator-retire-wording
status: in-progress
branch: claude/orchestrator-retire-wording
pr: none
plan: orchestrator-retire-wording
issue: 876
session: https://claude.ai/code/session_01J1YMK6BTDS88FPQ3otwLU8
agent: sonnet
updated: 2026-12-06
next: Re-run ci and verify, retire commit, PR, merge
---

## Goal

Plan orchestrator-retire-wording: fix three wording defects from issue #876.

## Decisions

- A1: confirmed — selftest pins retitle_ln < spawn_ln (RETIRE steps 3, 4).
- A2: confirmed — the intro sentence is in the `reffold` needle loop (one-spawner rule list).

## Review
- r1: (verifier) conf line and knob row ungrammatical after reword (fixed: "before it retires itself and starts its own successor")
- r2: (verifier) README Keeper paragraph fine (no change)
