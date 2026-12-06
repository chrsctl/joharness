---
workstream: run-prefix-followups
status: in-progress
branch: claude/861-run-prefix-followups
pr: none
plan: create-session-run-prefix-followups
issue: 861
session: https://claude.ai/code/session_01J1YMK5wQ8M8iD46u75r46J
agent: sonnet
updated: 2026-12-06
next: Confirm post-fix ci green (scratchpad post-ci.out), run verify, record review, finish, open PR (Closes #861; flag point 4 hypothesis)
---

## Goal

Finish #862's `Run ` prefix rule across the remaining spellings, and decide what SWAP hands a successor.

## Decisions

- Point 4: successor prompt carries only inert bookkeeping keys, framed as data; action-shaped keys dropped (plan). Classifier cause is a hypothesis: flag on the PR.

## Review
