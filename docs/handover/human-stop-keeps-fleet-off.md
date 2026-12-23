---
workstream: human-stop-keeps-fleet-off
status: in-progress
branch: claude/human-stop-keeps-fleet-off
pr: none
plan: human-stop-keeps-fleet-off
issue: 897
session: https://claude.ai/code/session_01J1YMK79mnhZEb5f94fH7F6
agent: opus
updated: 2026-12-23
next: Record the plan-checker findings, then build `fleet` in joharness.sh
---

## Goal

A human's bare Stop of the orchestrator keeps the fleet off until the human
resumes it; every other way an orchestrator ends recovers as today (issue 897,
option 2).

## Decisions

- A7: confirmed — `list_sessions` on 2026-12-23: rows with `origin: ios` (a
  human started them) carry no `parent_session_id`, every session a session
  made carries one.

## Rejected

- None yet.

## Review

- r0: claim only, nothing reviewed yet (no change)

## Blockers

None.

## Where to look

- `docs/plans/human-stop-keeps-fleet-off.md` — the plan.
