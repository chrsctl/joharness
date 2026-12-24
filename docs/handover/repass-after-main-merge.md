---
workstream: repass-after-main-merge
status: in-progress
branch: claude/repass-after-main-merge
pr: none
plan: repass-after-main-merge
issue: 1031
session: https://claude.ai/code/session_01J1YMK3uWxstz46UWTiFViZ
agent: opus
updated: 2026-12-24
next: Record the plan-checker's findings, run ci and verify, then the review passes
---

## Goal

An owed verifier re-pass must not disappear because the branch merged a `main`
that changed something under `docs/handover/` (issue 1031).

## Decisions

- A1: confirmed — the new A1 case fails on origin/main d8509ae0.
- A2: confirmed — same walks, first parents only, find the file and the commit.
- A3: confirmed for the false and the lost debt — that patch fails 3 of the new
  cases.
- Read the branch's own line (`--first-parent`) before the old walk, which stays
  as the fallback. In `fb_workstream` for every caller, so `feedback` and
  `upstream` recover such a record too (150 edges: 1354 -> 1355 findings, rest
  equal, 2026-12-24).
- Content is read with merges, names without: a pull of the same branch can
  bring the newer version, a merge of main must not bring its names.

## Rejected

- `--full-history ^origin/main` on every base: reads records of merged side
  branches (plan A3).

## Review

## Blockers

None.

## Where to look

- `joharness.sh:fb_workstream`, `joharness.sh:review_repass_owed`.
