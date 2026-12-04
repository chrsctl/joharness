---
workstream: audit-records-session-cost
status: in-progress
branch: claude/audit-records-session-cost
pr: none
plan: audit-records-session-cost
issue: none
session: https://claude.ai/code/session_01J1YMK4tH5MSFo8wn5c6iGr
agent: sonnet
updated: 2026-12-04
next: Measure A3 (get_session cost_usd on two retired managers' sessions), then build
---

## Goal

Audit rows record the session cost_usd; `retro --audit` prints cost sums (plan docs/plans/audit-records-session-cost.md).

## Decisions

## Review

## Blockers

None.

## Where to look

- `joharness.sh:conduct_rows`, `cmd_conduct`
