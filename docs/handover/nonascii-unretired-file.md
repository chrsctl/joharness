---
workstream: nonascii-unretired-file
status: in-progress
branch: manage/nonascii-unretired-file
pr: none
plan: nonascii-unretired-file
issue: 1039
session: https://claude.ai/code/session_01J1YMK4Gbj5CnyQfYvSYUjK
agent: sonnet
updated: 2026-12-24
next: Add the failing selftest case, then core.quotePath=false in fin_docs_at
---

## Goal

`finish` must tell a branch it has not retired a workstream file whose name is
not ASCII (issue 1039).

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:fin_docs_at`
- `.agents/harness/selftest/review.sh` — `ADDS     docs/handover/fin.md` case
