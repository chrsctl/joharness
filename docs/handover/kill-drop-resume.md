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
(KILL and § Retired stall); manager.md §3 says to act on it.

## Review

## Blockers

None.
