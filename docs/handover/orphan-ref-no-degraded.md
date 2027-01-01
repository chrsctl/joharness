---
workstream: orphan-ref-no-degraded
status: in-progress
branch: claude/festive-mccarthy-08n91v
pr: none
plan: fast
issue: none
session: https://claude.ai/code/session_01J1YMK7GLBowB5ymrVJg9fB
agent: sonnet
updated: 2027-01-01
next: Retire this file, run finish, open the pull request
---

## Goal

Every gx orchestrator starts with a false `DEGRADED — shallow clone` and some
with a red first command. Requester: "Fast lane fix issue in joharness and sync
back; hot fix gx before".

## Decisions

- gx carries the same bytes as joharness, so the sync back finds them current.
- A ref with no merge base is skipped only in a complete clone, with the base
  ref present and no item or record path anywhere in its history.

## Rejected

- Deleting `screens/decision-button-labels`: branches are the human's to
  delete, and the next screenshots branch brings the warning back.

## Review

- r1: (verifier) a shallow clone still prints the caveat (no change: its edges cannot be read; gx's orchestrator clones are complete, git refused `--unshallow` there)
- r2: (verifier) an orphan holding only docs/handover/README.md keeps the caveat (wontfix: errs to the safe side)
- r3: (verifier) the two refutes pass on empty output (fixed: an expect on the slots line goes first)
- r4: (verifier) a 107-column line in the Harness sync section (fixed: reflowed)
- r5: (verifier) a graft can hide an orphan's older history (wontfix: reasoned only, no clone here carries grafts)

## Blockers

None.

## Where to look

- `joharness.sh:dispatch_unrelated`, called by `dispatch_retired_edges`.
