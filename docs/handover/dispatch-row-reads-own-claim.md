---
workstream: dispatch-row-reads-own-claim
status: in-progress
branch: claude/dispatch-row-reads-own-claim
pr: none
plan: docs/plans/dispatch-row-reads-own-claim.md
issue: 917
session: https://claude.ai/code/session_01J1YMK54oqJGB6Um5c1GEUe
agent: sonnet
updated: 2026-12-22
next: Run ci, verify and the verifier, then finish
---

## Goal

One branch can carry two workstream files; each dispatch row must read the
file that claims its own item (issue 917).

## Decisions

- A1: confirmed — the row's `ws=` ended in `head -1`, whatever `$path` was.
- A2: confirmed — `queue-context.sh` claims= block reads `plan:` for every item kind.
- A3: confirmed — the new fixture (one branch, two claims, both orders) is red without the fix (see Review/PR).
- A4: confirmed — `handover-context.sh:rank_of`: live ranks 2/3, blocked 4, abandoned 5.
- Helper `claim_file_of` reads files only when the branch lists two or more.
- Other one-file picks read, none picks for a given item: `cmd_upgrade` (any claim, message only),
  `release_human` fallback and `dispatch_retired_edges` `swept` (the branch's retired record; item
  derived from it), the `-S` search in the verifier re-pass line (a commit, not a file).

## Review

## Blockers

None.

## Where to look

- `joharness.sh:cmd_dispatch` — `ws=` pick in the in-flight row loop.
