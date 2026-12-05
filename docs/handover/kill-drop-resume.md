---
workstream: kill-drop-resume
status: in-progress
branch: claude/eager-mayer-5lfpb0
pr: none
plan: fast
issue: none
session: https://claude.ai/code/session_01J1YMK4BcLUuT3iAZoVRKsJ
agent: haiku
updated: 2026-12-05
next: ci, verify, verifier at haiku, PR, finish, merge, then sync to gx
---

## Goal

Human, after gx manager web-through-go-front-reds sat idle: "orchestrator
stopped session and it did not continue itself. Can we improve". The KILL's
interrupt tells the session to stop and wait; it pushed its handover (head
moved, 18:55:53), so the second half drops `killing=` — and nothing wakes it.
Only the next pass's IDLE nudge would, one pass late and asking for a second
handover. Fix: the dropped kill sends a continue message in the same pass
(KILL and § Retired stall), named in orchestrator.md § Never.

## Review

- r1: (verifier) continue message breaks orchestrator.md § Never (nudge text only) (fixed: WAKE named there as the one other text)
- r2: (verifier) no transport / not-delivered path; record dropped before the send (fixed: drop only on delivered, else ledger `killing=<moved head>` so the next pass finishes the kill)
- r3: (verifier) LOOP inherits the send (fixed: LOOP sends no WAKE)
- r4: (verifier) send clause reads as part of the Else path (fixed: "Head not moved = the kill proceeds")
- r5: (verifier) retired text names Loop step 7 and `next:`, which a retired file lacks (fixed: "Continue finish (manager.md §4)"; manager.md change dropped, WAKE text carries the instruction, size bound)
- r6: (verifier) "not RUNNING" covers ARCHIVED/COMPLETED/PENDING (fixed: WAKE on IDLE only; other states drop and leave it to the health table)
- r7: (verifier) manager with no WAKE delivered sits idle (no change: the undelivered path now finishes the kill, and a successor resumes)
- r8: edge review of the final diff: WAKE gated on IDLE and delivery, LOOP excluded, § Never names it; ci pass, verify 6 passed 0 failed (no change)

## Blockers

None.
