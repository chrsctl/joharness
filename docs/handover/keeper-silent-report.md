---
workstream: keeper-silent-report
status: in-progress
branch: manager/keeper-silent-report
pr: none
plan: keeper-silent-report
issue: none
session: https://claude.ai/code/session_01J1YMK3NfaMiE3yC8hucRUz
agent: sonnet
updated: 2026-12-03
next: Edit orchestrator.md, orchestrator-reference.md, selftest/orchestrated.sh per the plan; run ci and verify
---

## Goal

Orchestrator reports a dead heartbeat once, past 2x the pass bound (plan keeper-silent-report).

## Decisions

- A1: confirmed — orchestrator.md step 4 holds `pass=<…> [retire=yes]`.
- A2: confirmed — orchestrated.md says nothing swaps without a heartbeat.

## Review

## Blockers

None.

## Where to look

- `.claude/commands/orchestrator.md` — RETIRE paragraph in step 4.
