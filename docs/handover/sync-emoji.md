---
workstream: sync-emoji
status: in-progress
branch: claude/beautiful-einstein-04t0gu
pr: none
plan: sync-emoji-skip-finish
issue: none
session: https://claude.ai/code/session_01J1YMK3uhNcqMZ8koEUoC5b
agent: sonnet
updated: 2026-12-24
next: wait for the requester on a pull request; do NOT run finish
---

## Goal

"Add emoji to harness sync". Requester: do not run finish.

## Decisions

- Requester: "Add it to the protocol to skip on harness sync": step 7 now says a
  harness sync pull request skips `finish`; `ci` and `verify` stand in.
- Requester: "We just don't want to run a full finish in the child repo": rule
  is scoped to consumers, and no doc line asks for their suites by hand.
- Emoji prefix each sync report line; label text unchanged, so readers matching
  `AHEAD   <path>` or `layer   <name>` still match. `log`/`warn` lines untouched.

## Rejected

- None.

## Review

- r1: bootstrap-consumer.sh awk reads the report's first word; the emoji moved `AHEAD` to the second (fixed)
- r2: AGENTS.md over the reading budget (fixed)
- r3: (verifier) skipped-lint condition asks for a finish the sync may not run (fixed)
- r4: (verifier) local mode skips the consumer's local-check on a sync (wontfix: the requester wants no full run in the child repo)
- r5: (verifier) consumer-repos.md "Local checks" pointed at removed advice (fixed)
- r6: (verifier) detail lines under a header carry no emoji (no change)
- r7: (verifier) rationale in the AGENTS.md rule (fixed)
- r8: (verifier) AGENTS.md no longer said what stands in for finish (fixed)
- r9: four files is over the fast lane's bound (fixed)
- r10: (verifier) sonnet pass over the full diff: step 7's first condition did not carry the sync exception (fixed)
- r11: (verifier) the plan was written after the build (no change)
- r12: a consumer break can pass a CATCH-UP or scoped finish; the doc said the next finish shows it (fixed)
- r13: ci green with shellcheck SKIPPED, or a dirty tree, could stand in for finish (fixed)

## Blockers

None.

## Where to look

- `.agents/scripts/sync-to-consumer.sh:sync_file` — report lines.
