---
workstream: run-end-messages-nobody
status: in-progress
branch: claude/festive-mccarthy-08n91v
pr: none
plan: fast
issue: none
session: https://claude.ai/code/session_01J1YMK7GLBowB5ymrVJg9fB
agent: sonnet
updated: 2027-01-01
next: running 60m: verifier and ci, then record the review and finish
---

## Goal

"We constantly respawn orchestrators why?" A gx orchestrator that drained sent
its parent, the keeper, a done message; the keeper reads any message as a
doorbell and started another one seconds later (2027-01-01 20:13 UTC).

## Decisions

- The rule goes to RUN END, not the keeper: REROOT needs the doorbell, and the
  keeper never reads a message's text.
- The duplicate title's spelling left RUN END for the byte budget; the
  reference, "## 0. Start" step 3, already carries it.

## Rejected

- The keeper reading the message text: untrusted text would decide a spawn.

## Review

- r1: (verifier) the rule is prose and its test pins the words, not a live run's behaviour (wontfix: a session's sends are not visible to git; the keeper-side check is its own plan)
- r2: (verifier) "starts another orchestrator" holds only when none is LIVE (no change: always so at a run's end)

## Blockers

None.

## Where to look

- `.claude/commands/orchestrator.md` §4, RUN END.
