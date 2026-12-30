---
workstream: verifier-spawn-long-run
status: in-progress
branch: manage/verifier-spawn-long-run
pr: none
plan: verifier-spawn-long-run
issue: none
session: https://claude.ai/code/session_01J1YMK7QGgUXN57b827iqV3
agent: sonnet
updated: 2026-12-30
next: Edge review (/code-review high, verifier), then retire and PR
---

## Goal

Plan docs/plans/verifier-spawn-long-run.md: a manager must not be killed as
stalled while its verifier runs.

## Decisions

- A1: refuted — `ci` calls `review_report` only under `review_on`; this repo's
  conf says `JOHARNESS_REVIEW=off`. The line still reaches a manager through
  `./joharness.sh review` (Loop step 5). Plan fixed.
- A2: confirmed — `docs/plans/` holds only this plan and `RETIRED.md`; open
  issues listed with `gh api` show none covering it.

## Review

## Blockers

None.

## Where to look

- `joharness.sh:review_recipe` — the review stage the verifier line sits in.
