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
next: Change lint_retire_outcome to walk to the branch tip on a merge ref, add selftest cases
---

## Goal

The repair retire_outcome_hint prescribes must pass the GitHub lint job, which
checks out the pull request merge ref (issue #975).

## Decisions

- Built directly, no worker: two small files.

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:lint_retire_outcome` — the walk.
