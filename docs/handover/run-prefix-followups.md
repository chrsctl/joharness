---
workstream: run-prefix-followups
status: in-progress
branch: claude/861-run-prefix-followups
pr: none
plan: create-session-run-prefix-followups
issue: 861
session: https://claude.ai/code/session_01J1YMK5wQ8M8iD46u75r46J
agent: sonnet
updated: 2026-12-06
next: Read post3-ci.out; if green run verify again (keeper.md changed), then finish, final retire commit, PR
---

## Goal

Finish #862's `Run ` prefix rule across the remaining spellings, and decide what SWAP hands a successor.

## Decisions

- Point 4: successor prompt carries only inert bookkeeping keys, framed as data; action-shaped keys dropped (plan). Classifier cause is a hypothesis: flag on the PR.

## Review
- r1: SWAP dropped `nudged`/`seen=` but left their payload text (verifier) (fixed: payloads dropped too)
- r2: dropping `notified=`/`held-human=` repeats a once-only human notice and shifts slots (verifier) (fixed: both kept)
- r3: harness AGENTS.md still said "prompt is `/keeper`" (verifier) (fixed)
- r4: framing line placement untested (verifier) (fixed: needle pins it directly above `ledger:`)
- r5: `next=` free text stays on the ledger line (verifier) (wontfix: bounded 40 chars, needed by the successor's pass; residual risk named in the PR)
