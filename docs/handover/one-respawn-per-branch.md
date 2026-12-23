---
workstream: one-respawn-per-branch
status: in-progress
branch: manager/one-respawn-per-branch
pr: none
plan: one-respawn-per-branch
issue: 942
session: https://claude.ai/code/session_01J1YMK5ZQnfuUamaRVvPLPp
agent: opus
updated: 2026-12-23
next: Design the health read of a stem, then write the rule text
---

## Goal

Issue 942: the health pass must never put a second manager onto a branch that
already has a live successor.

## Decisions

- None yet.

## Rejected

- None yet.

## Review

- r1: claim commit, nothing reviewed yet (no change)

## Blockers

None.

## Where to look

- `.claude/commands/orchestrator.md:RESPAWN` — the rows and the respawn prompt.
