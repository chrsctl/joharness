---
workstream: keeper-refusal-push
status: in-progress
branch: claude/keeper-refusal-push-870
pr: none
plan: fast
issue: 870
session: https://claude.ai/code/session_01J1YMK6d74zmmNkqbWGkR8D
agent: sonnet
updated: 2026-12-06
next: Confirm ci and verify green, retire workstream file, open PR Closes #870, finish, merge
---

## Goal

#870 decision: keeper keeps its spawn attempt; a refused `create_session` sends one
`PushNotification` per outage.

## Decisions

- Fast lane; paths: keeper.md, selftest/orchestrated.sh, orchestrated.md.

## Review

- r1: once-per-outage rests on wake memory a compaction drops (verifier) (wontfix: the decision keys it to "a later wake has seen a LIVE orchestrator"; worst case is one duplicate or one missed push, no state store exists for the keeper)
- r2: orchestrated.md over-general on manual restart (verifier) (fixed: "while the refusal persists", later wake still tries)
- r3: needle pinned only the first clause (verifier) (fixed: second needle on the LIVE-read reset)
- r4: "it" ambiguous vs lineage push (verifier) (fixed: "this push (not the lineage one)")

## Blockers

None.

## Where to look

- `.claude/commands/keeper.md` step 3
