---
workstream: sync-emoji
status: in-progress
branch: claude/beautiful-einstein-04t0gu
pr: none
plan: fast
issue: none
session: https://claude.ai/code/session_01J1YMK3uhNcqMZ8koEUoC5b
agent: sonnet
updated: 2026-12-24
next: verify and review; do NOT run finish (requester's instruction)
---

## Goal

"Add emoji to harness sync". Requester: do not run finish.

## Decisions

- Requester: "Add it to the protocol to skip on harness sync": step 7 now says a
  harness sync pull request skips `finish`; `ci` and `verify` stand in.
- Requester: "We just don't want to run a full finish in the child repo": rule
  is scoped to consumers, and no doc line asks for their suites by hand.
- Emoji prefix each sync report line; label text unchanged, so readers matching
  `AHEAD   <path>` or `layer   <name>` still match. stderr log/warn lines untouched.

## Rejected

- None.

## Review

## Blockers

None.

## Where to look

- `.agents/scripts/sync-to-consumer.sh:sync_file` — report lines.
