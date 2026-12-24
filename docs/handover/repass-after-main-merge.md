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
next: Take the plan-checker's findings, then read the branch's own first-parent line in fb_workstream and review_repass_owed
---

## Goal

An owed verifier re-pass must not disappear because the branch merged a `main`
that changed something under `docs/handover/` (issue 1031).

## Decisions

- None yet.

## Rejected

- `--full-history ^origin/main` on every base: reads records of merged side
  branches (plan A3).

## Review

## Blockers

None.

## Where to look

- `joharness.sh:fb_workstream`, `joharness.sh:review_repass_owed`.
