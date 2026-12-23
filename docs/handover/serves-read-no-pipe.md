---
workstream: serves-read-no-pipe
status: in-progress
branch: claude/serves-read-no-pipe
pr: none
plan: serves-read-no-pipe
issue: 963
session: https://claude.ai/code/session_01J1YMK5QewWPytjzr2BA4ex
agent: sonnet
updated: 2026-12-23
next: Run ci, verify, review and verifier, then finish
---

## Goal

A plan with a `serves:` key never reads as `serves: all` (docs/plans/serves-read-no-pipe.md, issue 963).

## Decisions

- A1: confirmed — ci-graph-lint topic alone, 2026-12-23: the new case (plan over 1 MiB, `serves: 1`) is 175/0 with the here-string, 174/1 with the pipe restored.
- A2: confirmed for size only — `wc -c docs/plans/*.md`, 2026-12-23: largest plan 11581 bytes, under the pipe buffer; a race at that size was not measured.

## Blockers

None.
