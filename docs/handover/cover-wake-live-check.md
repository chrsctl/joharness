---
workstream: cover-wake-live-check
status: in-progress
branch: claude/cover-wake-live-check
pr: none
plan: cover-wake-live-check
issue: 918
session: https://claude.ai/code/session_01J1YMK7UThAKcSVjqgAVBpm
agent: sonnet
updated: 2026-12-22
next: Verifier pass, ci, verify, retire and open the pull request (Closes #918, Refs #944)
---

## Goal

Record what a real self-swapped orchestrator did with the cover wake (issue
873, issue 918). No file changes beyond the queue's own.

## Decisions

- A1: confirmed — `list_triggers` (`recurring` false, `include_completed` true, pages 1 and 2 of more): three fired `cover=yes` wakes for chrsctl/joharness, one pending.
- A2: confirmed — `list_events` on session_01J1YMK3irG1hMri9ukjJr2E back to its first event: the original prompt's turn was cut at 07:33, resumed 18:56, made `send_later` `cover=yes` at 18:57:16, first `result` at 18:57:47.
- (a) judged by turn order on that session only. Sessions 7DZV (created 19:53:06, wake 19:53:33) and 4s1v (created 20:50:03, wake 20:50:28): creation and wake times only.
- (b) read on all three: `get_session`, title retired, one report line, no other call. Fired at 19:58:33, 20:54:18, 21:51:29. Pass entry runs Retired before Cover, so this is as written and no `defect:`.

## Rejected

## Review

- r1: Cover past Retired never ran live (all three samples were retired titles) (wontfix: forcing a sample is out of scope; leftover #944)
- r2: first sample armed the wake after dispatch reads, later than COVER WAKE's ordering (wontfix: rule edits out of scope; leftover #944)

## Blockers

None.

## Where to look

- `docs/plans/cover-wake-live-check.md` — steps and acceptance.
