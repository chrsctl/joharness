---
workstream: audit-records-session-cost
status: in-progress
branch: claude/audit-records-session-cost-r2
pr: none
plan: audit-records-session-cost
issue: none
session: https://claude.ai/code/session_01J1YMK4tH5MSFo8wn5c6iGr
agent: sonnet
updated: 2026-12-04
next: ci + verify green once more after r1/r2 fix; retire (delete workstream + plan), PR, finish, merge
---

## Goal

Audit rows record the session cost_usd; `retro --audit` prints cost sums (plan docs/plans/audit-records-session-cost.md).

## Decisions

- A1: confirmed — conduct_rows finds columns by header name.
- A2: confirmed — retired workstream files carry `session:` (sample lines read it).
- A3: confirmed — get_session on ended sessions: session_0126bZYruEVL7vNBLb7RXF4v cost_usd 116.52; session_01CoyUYZVH6ezxbfyDWhR6bE cost_usd 20.93.
- A4: confirmed — get_session read both sessions of the same account.

## Review

- r1: conduct_rows lost the cost of a row whose note holds an escaped pipe (verifier) (fixed: pipes masked before the split; selftest row `x \| y | 4.00` sums)
- r2: sample line could print `session ?` for an unreadable retire, which retro-audit.md does not define (verifier) (fixed: prints `session none`; the row cost is then `-`)
- r3: scout.sh corder matches by substring prefix `<stem> session ` — looser than -x but anchored by the 12-space prefix (verifier) (wontfix: the sample line now carries the suffix by the plan's own scope; edit is the minimum)
- r4: A3/A4 record absent from the diff (verifier) (no change: recorded in ## Decisions above)

## Blockers

None.

## Where to look

- `joharness.sh:conduct_rows`, `cmd_conduct`
