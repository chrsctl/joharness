---
workstream: retire-outcome-merge-ref
status: in-progress
branch: manager/retire-outcome-merge-ref
pr: none
plan: retire-outcome-merge-ref
issue: 975
session: https://claude.ai/code/session_01J1YMK3TvLXZLrDRqXX3GoL
agent: sonnet
updated: 2026-12-23
next: ci running since 11:19 UTC (first launch hung on a stray cat); then verify, old-code check of case 25, verifier
---

## Goal

The repair retire_outcome_hint prescribes must pass the GitHub lint job, which
checks out the pull request merge ref (issue #975).

## Decisions

- Built directly, no worker: two small files.
- A1: confirmed — ci.yml uses actions/checkout on pull_request with no ref.
- A3: confirmed — checkout leaves refs/pull/N/merge detached, a session is on a branch; case 27 pins it.

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:lint_retire_outcome` — the walk.
