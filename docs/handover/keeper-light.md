---
workstream: keeper-light
status: in-progress
branch: claude/keeper-light-67dy4o
pr: none
plan: fast
issue: none
session: https://claude.ai/code/session_01J1YMK7YN6hBMCK9E5ZzKK8
agent: haiku
updated: 2026-12-23
next: Run finish, open the pull request, merge
---

## Goal

The requester wants the keeper session small and lightweight. Its update
workflow check (step 1b) now has an owner, the orchestrator
(`orchestrator-reference.md` § Harness sync), so it leaves the keeper.

## Decisions

- Off by default (requester): no `JOHARNESS_SYNC`, no update alert at all.

## Rejected

- Keeping a short skip line in the keeper: a duty it reads hourly and never runs.

## Review

- r1: (verifier) the roles table still gave the keeper the update-workflow read (fixed)
- r2: (verifier) reading-budget.sh would let the keeper grow back to 10126 bytes (fixed: a tighter pin beside the keeper's own cases, the lane holds three paths)

## Blockers

None.

## Where to look

- `.claude/commands/keeper.md`, `.agents/docs/orchestrated.md` § heartbeat.
