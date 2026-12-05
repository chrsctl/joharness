---
workstream: long-run-declared
status: in-progress
branch: claude/eager-mayer-5lfpb0
pr: none
plan: long-run-declared
issue: none
session: https://claude.ai/code/session_01J1YMK4BcLUuT3iAZoVRKsJ
agent: sonnet
updated: 2026-12-05
next: ci, verify, verifier at sonnet, PR, finish, merge, then sync to gx
---

## Review

- r1: (verifier) an IDLE manager waiting on its background run is nudged, then respawned: the IDLE/PENDING nudge row ignored `LONG RUN` (fixed: that row reads push age `not LONG RUN`; § Long run says the orchestrator nudges nothing, IDLE or RUNNING)
- r2: (verifier) window measured from the branch's last push, docs said "the push that wrote it" (fixed: docs and comment say last push; any push restarts it)
- r3: (verifier) analysis header printed the plain STALL? threshold (fixed: names the declared N)
- r4: (verifier) over-cap case passed with a hardcoded 120 (fixed: cap set to 100, off the default, expected 145m)
- r5: (verifier) KILL re-read baseline ambiguous (fixed: moved past the nudge's ledger)
- r6: edge review of the final diff: dispatch widening tested by four cases, IDLE row and KILL re-read in rule text, pointers resolve; ci pass, verify 6 passed 0 failed (no change)

## Blockers

None.
