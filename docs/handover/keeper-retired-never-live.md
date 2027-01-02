---
workstream: keeper-retired-never-live
status: in-progress
branch: claude/keeper-retired-never-live
pr: none
plan: fast
issue: 1094
session: https://claude.ai/code/session_01J1YMK3yudeDtzpALUsusW1
agent: haiku
updated: 2027-01-02
next: Run ci and the haiku verifier, record the review, retire and open the pull request
---

## Goal

REROOT hands a retired orchestrator's fleet to the keeper. The keeper read the fallback wake REROOT leaves as proof of life and started no successor (issue 1094).

## Decisions

- The rule goes in `keeper.md` step 2, not only in the reference: the keeper reads that one file on a wake.

## Review

## Blockers

None.

## Where to look

- `.claude/commands/keeper.md` step 2 — the LIVE definition the keeper applies.
