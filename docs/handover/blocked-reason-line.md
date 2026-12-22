---
workstream: blocked-reason-line
status: in-progress
branch: claude/blocked-reason-line
pr: none
plan: blocked-reason-line
issue: none
session: https://claude.ai/code/session_01J1YMK4JYoxdSr8tVmqeXVX
agent: sonnet
updated: 2026-12-22
next: ci, verify, verifier pass, then retire and PR
---

## Goal

`dispatch` shows which blocked managers share one outside-cause reason word, so one answer can release several.

## Decisions

- A1: confirmed - `grep -n "manager(s) blocked\|BLOCKED: the human's" joharness.sh` shows one flag and one count line.
- A2: confirmed - `cmd_dispatch` gathers `mergewait` per row and groups it in `awk`.
- No worker subagents: the build is one short hunk plus its cases, smaller than a worker prompt for it.
- With the `joharness.sh` hunk stashed, `bash .agents/harness/selftest.sh` (2026-12-22): 4823 passed, 2 failed (the two cases expecting the line); with it, 4825 passed, 0 failed.

## Rejected

None.

## Review

## Blockers

None.
