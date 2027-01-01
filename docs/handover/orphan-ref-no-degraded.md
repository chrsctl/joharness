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
next: Run ci, verify and the verifier, record the review, then finish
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

## Blockers

None.

## Where to look

- `joharness.sh:dispatch_unrelated`, called by `dispatch_retired_edges`.
