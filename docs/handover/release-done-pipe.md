---
workstream: release-done-pipe
status: in-progress
branch: claude/release-done-pipe
pr: none
plan: release-done-pipe
issue: 939
session: https://claude.ai/code/session_01J1YMK6sjtA6sdzy56cb7GQ
agent: sonnet
updated: 2026-12-23
next: Run ci, verify, verifier; then PR and merge
---

## Goal

A branch holding code must never read as a releasable `done, no pull request` claim.

## Decisions

- A1: confirmed — the plan's command printed `wrong` (2026-12-23, this container); the new case FAILS with `joharness.sh` unfixed, passes fixed.
- A2: not re-taken — the fix removes the pipe, so nothing depends on its rate.

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:release_done_only` — the pipe.
