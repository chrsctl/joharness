---
workstream: repass-reads-every-own-record
status: in-progress
branch: claude/repass-reads-every-own-record
pr: none
plan: repass-reads-every-own-record
issue: 1077
session: https://claude.ai/code/session_01J1YMK5fsV99SydfbR2K3FJ
agent: opus
updated: 2026-12-25
next: Check assumptions A1-A4, run the plan-checker, then build the record-set helper in joharness.sh
---

## Goal

`review` must not miss a verifier re-pass, nor hide the fix from it, because
the branch has more than one workstream record or moved one (issue 1077).

## Decisions

None yet.

## Rejected

None yet.

## Review

- r1: no pass has run yet (no change)

## Blockers

None.

## Where to look

- `joharness.sh:review_repass_owed` — the owed line.
- `joharness.sh:fb_workstream_at` — the one-record pick.
