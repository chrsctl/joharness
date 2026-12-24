---
workstream: rescope-docs-names-non-ascii
status: review
branch: manage/rescope-docs-names-non-ascii
pr: none
plan: none
issue: none
session: https://claude.ai/code/session_01J1YMK7SQAWRFtAWHVwf7Z2
agent: sonnet
updated: 2026-12-24
next: Review the scope line edit, retire this file, open the PR, finish, merge
---

## Goal

Surveyor pass: release ci-stage-output-escaped, held behind
docs-names-non-ascii on `.agents/harness/selftest/retro.sh`.

## Decisions

- Holder's diff on retro.sh (origin/manage/docs-names-non-ascii 1525e8b) is an
  append at end of file, and the held plan adds one case there: `shared:`.
- The two plans' other common paths are already `shared:` on both sides.

## Rejected

- Nothing.

## Review

- r1: (verifier) Where-to-look said shared on one side releases; wave_split_hit needs both sides (fixed)
- r2: (verifier) pass over 219e546c..d89356ff: 1 findings (no change)
- r3: (verifier) re-pass prompt carried one phrase beyond the listed fields (wontfix: range identical without it)
- r4: (verifier) pass over d89356ff..8662744d: 1 findings (no change)

## Blockers

None.

## Where to look

- `.agents/harness/queue-context.sh:wave_split_hit` — released only when both sides are shared.
