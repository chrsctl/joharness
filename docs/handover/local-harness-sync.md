---
workstream: local-harness-sync
status: in-progress
branch: claude/modest-cerf-67dy4o
pr: none
plan: fast
issue: none
session: https://claude.ai/code/session_01J1YMK7YN6hBMCK9E5ZzKK8
agent: haiku
updated: 2026-12-23
next: Run finish, open the pull request, merge
---

## Goal

A consumer whose `update.yml` cannot run (Actions refused by billing) gets an
alert from the keeper and no update. The requester asked for the sync to run
locally instead, enabled by an environment variable, and not from the keeper;
fast lane, then a sync to the consumer.

## Decisions

- `JOHARNESS_SYNC=local`, environment only. `joharness.conf` is a core path
  and the outage belongs to the environment, as with `JOHARNESS_CHECKS`.
- The orchestrator detects with `upgrade --dry-run` and spawns one session.
  No shell code: the command already reports what would change.
- Off by default (requester). `actions` = the orchestrator watches
  `update.yml`, for a consumer whose sync runs there. The requester wants
  the keeper session small; its step 1b leaves in a second fast-lane branch,
  after this one, so no gap has nobody watching.
- Watch pushes on a run newer than yesterday 00:00 UTC, no memory needed.
- The clock is the ledger plus git (an unmerged or a just-merged sync branch),
  so a new orchestrator without the ledger never doubles a sync.

## Rejected

- Keeper spawns the sync: it is the only spawner of orchestrators and nothing
  else; another duty there is what made it alert on what it cannot fix.
- A `sync DUE` line in `dispatch`: new shell, knob table and tests, past the
  fast lane's three paths.

## Review

- r1: (verifier) six pins in selftest/orchestrated.sh red on reworded lines of orchestrator.md (fixed)
- r2: (verifier) a trim dropped "or command" from the role-session rule (fixed)
- r3: (verifier) the other trims there are not sync text (no change: the file sits at its byte bound, each pays for the pointer and keeps its rule)
- r4: (verifier) keeper.md still alerts, twice under `actions` (no change: branch claude/keeper-light-67dy4o removes its check next, so no gap has nobody watching)
- r5: (verifier) exit 2 with an unreadable path and nothing ahead read as AHEAD (fixed)
- r6: (verifier) the values are case-sensitive (no change: anything else = off is the written rule)

## Blockers

None.

## Where to look

- `.agents/docs/orchestrator-reference.md` § Harness sync.
- `.agents/harness/selftest/reading-budget.sh`: `orchestrator.md` sits 3 bytes
  under its bound, so its pointer is paid for by trims there.
