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
next: Read pre-fix ci output (scratchpad pre-ci.out) to confirm new selftest cases FAIL, then fix points 1-4 and run ci/verify/finish
---

## Goal

Finish #862's `Run ` prefix rule across the remaining spellings, and decide what SWAP hands a successor.

## Decisions

- Point 4: successor prompt carries only inert bookkeeping keys, framed as data; action-shaped keys dropped (plan). Classifier cause is a hypothesis: flag on the PR.

## Review
