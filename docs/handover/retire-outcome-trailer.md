---
workstream: retire-outcome-trailer
status: in-progress
branch: claude/retire-outcome-trailer
pr: none
plan: retire-outcome-trailer
issue: none
session: https://claude.ai/code/session_01J1YMK4AnEH7JmqjGg4Wrft
agent: sonnet
updated: 2026-12-04
next: Build lint_retire_outcome, selftest topic, docs; then verify and finish
---

## Goal

Plan `retire-outcome-trailer`: every commit deleting a plan file carries an `Outcome:` trailer, checked by `ci`.

## Decisions

- A1: confirmed — `git grep -n Outcome -- joharness.sh` prints nothing on base (checked below).
- A2: confirmed — `Churn-research` is read with `%(trailers:key=…,valueonly,unfold)` at joharness.sh:855.
- A3: confirmed — plan deletions land through branches whose `ci` runs.
- A4: confirmed — `lint_plans_in_diff` resolves `origin/${HANDOVER_BASE_BRANCH:-main}` and handles no merge-base.

## Review

## Blockers

None.

## Where to look

- `joharness.sh:lint_retire_outcome` — the new stage.
