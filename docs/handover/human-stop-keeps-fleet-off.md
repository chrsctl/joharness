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

- A1: not observable here (no session can press Stop); in the human pull request.
- A2: confirmed — `claude --version` here printed 2.1.357.
- A3: confirmed — `.agents/scripts/sync-to-consumer.sh` syncs `hooks`.
- A5: half confirmed — a session's shell carries `cse_…`; the hook's own
  environment not observed.
- A6: not observed; the fence holds first, so either answer is safe.
- A7: confirmed — `list_sessions` on 2026-12-23: rows with `origin: ios` (a
  human started them) carry no `parent_session_id`, every session a session
  made carries one.

## Rejected

- None yet.

## Review

- r1: (plan-checker) a stopped session with a retired title both holds and never holds (fixed: the record's name wins, it retitles itself live)
- r2: (plan-checker) a retried `hold` could land over a Stop (fixed: `hold` refuses with exit 3, `hold --resume` is the human's)
- r3: (plan-checker) `fleet state` names no holder, so release/hold rules could not be run (fixed: ownership checked inside the command)
- r4: (plan-checker) the id in `notified` and the time in `stopped` undefined (fixed)
- r5: (plan-checker) a failed hold defined for the typed resume only (fixed)
- r6: (plan-checker) a typed question in a stopped session would arm a wake (fixed)
- r7: (plan-checker) Acceptance named no command or failure (fixed)
- r8: (plan-checker) negative cases could pass for the wrong reason, no race case (fixed)
- r9: (plan-checker) `source: user` also covers an interrupt with no named sender (wontfix: A8, the notification names the way back)
- r10: (plan-checker) no `## Issue remainder` for the human parts (fixed)
- r11: (plan-checker) two in-flight plans share files, unnamed (fixed)
- r12: (plan-checker) `stop-and-limit-recovery` described as unmerged (fixed)

## Blockers

None.

## Where to look

- `docs/plans/human-stop-keeps-fleet-off.md` — the plan.
