---
workstream: successor-cover-wake
status: in-progress
branch: claude/successor-cover-wake
pr: none
plan: successor-cover-wake
issue: 873
session: https://claude.ai/code/session_01J1YMK4xxrUTRNKWWkREoMg
agent: opus
updated: 2026-12-22
next: Settle A1 to A3, run the plan-checker, then edit the documents
---

## Goal

A self-swap successor arms its own cover wake in its first turn, so a keeper
wake inside that turn reads it LIVE (issue 873, option 1).

## Decisions

- A1: refuted as planned — 2026-12-22, `list_triggers` `recurring` false with
  `enabled` unset listed 4 pending wakes and no fired one; adding
  `include_completed` true listed fired ones (`enabled` false, `ended_reason`
  `run_once_fired`), newest `created_at` first. Plan fixed: the fired read
  passes `include_completed` true and pages until the session's own cover wake.
- A2: confirmed — `orchestrator-reference.md` § RETIRE step 1.
- A3: confirmed — `keeper.md` step 2, Candidates: prompt prefix, exact title.
- One cover wake per successor: the restart a cover wake runs arms none, else
  a successor that keeps dying reads LIVE for ever.

## Rejected

None yet.

## Review

## Blockers

None.

## Where to look

- `docs/plans/successor-cover-wake.md` — the plan.
