---
workstream: split-reaches-a-manager
status: in-progress
branch: claude/split-reaches-a-manager-9c41
pr: none
plan: split-reaches-a-manager
issue: 901
session: https://claude.ai/code/session_01J1YMK6zaeHcScWkZbspbLY
agent: sonnet
updated: 2026-12-22
next: ci, verify, review, finish
---

## Goal

A manager whose item is too large, with no question to post, never reads SPLIT
in manager-reference.md § Question; search rules are met late.

## Decisions

- A1: confirmed — `grep -n -i "split\|too large"` on the base manager.md hits only line 53 (sub-tasks).
- Built without workers: two small edits, one file pair.

## Rejected

## Review

- r1: (verifier) pass over origin/main..4913ba76, plus own edge read: 0 findings (no change)

## Blockers

None.

## Where to look

- `.claude/commands/manager.md` §3.
