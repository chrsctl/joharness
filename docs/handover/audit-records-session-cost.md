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
next: Build is in the tree (joharness.sh, retro.sh, retro-audit.md, conduct-log.md); read ci + selftest result, run base-fail check, verify, review, finish
---

## Goal

Audit rows record the session cost_usd; `retro --audit` prints cost sums (plan docs/plans/audit-records-session-cost.md).

## Decisions

- A1: confirmed — conduct_rows finds columns by header name.
- A2: confirmed — retired workstream files carry `session:` (sample lines read it).
- A3: confirmed — get_session on ended sessions: session_0126bZYruEVL7vNBLb7RXF4v cost_usd 116.52; session_01CoyUYZVH6ezxbfyDWhR6bE cost_usd 20.93.
- A4: confirmed — get_session read both sessions of the same account.

## Review

## Blockers

None.

## Where to look

- `joharness.sh:conduct_rows`, `cmd_conduct`
