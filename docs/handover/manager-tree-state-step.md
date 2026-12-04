---
workstream: manager-tree-state-step
status: review
branch: claude/manager-tree-state-step
pr: none
plan: manager-tree-state-step
issue: 837
session: https://claude.ai/code/session_01J1YMK4MxS5f8fkk7cdx1mz
agent: sonnet
updated: 2026-12-04
next: Add tree-state clause to manager.md §4 within byte bound, add selftest case, verify, finish
---

## Goal

Make `manager.md` §4 tell a manager to run `./joharness.sh tree-state` around the verifier spawn (plan manager-tree-state-step).

## Decisions

- A1: confirmed — `git grep tree-state -- .claude/commands/manager.md` prints nothing.
- A2: confirmed — `wc -c` prints 10277, bound 10279.
- A3: confirmed — fence rule present in subagents.md line 87.

## Review

- r1: (verifier) clean pass, tree-state fence held (four lines equal); selftest case checks word presence only (no change: plan asks exactly that)

## Blockers

None.

## Where to look

- `.claude/commands/manager.md:## 4. Finish`
