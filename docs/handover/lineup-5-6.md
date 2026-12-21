---
workstream: lineup-5-6
status: in-progress
branch: claude/pensive-faraday-x1obkw
pr: none
plan: fast
issue: none
session: https://claude.ai/code/session_01J1YMK7Pscn727b3sFcFTep
agent: haiku
updated: 2026-12-21
next: Record the verifier pass, retire this file, open and merge the pull request
---

## Goal

Requester, 2026-12-21: the harness, its plans and its managers use Opus 5.6
and Sonnet 5.6, as gx already does.

## Decisions

- Only the Lineup changes: plans and `create_session` name tiers, never IDs.
- `JOHARNESS_MAX_MANAGERS` stays 4 here: core path, asked of the requester.

## Rejected

- None.

## Review

- r1: self review of the whole diff: clean pass (no change)
- r2: (verifier) Sonnet 5.6 effort default and the unchanged prices have no source in the checkout (no change: both read from the claude-api skill 2026-12-21, as the stamp says)
- r3: (verifier) pass over c5771bd9..d326f58e: 1 findings (no change)

## Blockers

None.

## Where to look

- `.agents/docs/agent-selection.md` — the Lineup table.
