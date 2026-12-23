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
next: Verifier re-pass on case 28, then merge origin/main, retire, PR, finish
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

- r1: on a pull request's merge ref `fast_lane_ws` misses a retired `plan: fast` file, so the fast lane bound goes unchecked; reproduces on origin/main 10a0c39a (wontfix: outside this item, filed #982)
- r2: a pull request whose base is not main still reds a repaired head on its merge ref (wontfix: the plan puts it out of scope, filed #983)
- r3: (verifier) no case pinned the ancestor guards: both removed, cases 25 to 27 stayed green (fixed)
- r4: (verifier) re-pass: case 28 stayed green with the HEAD^1 guard alone removed, so it isolated nothing (fixed)
- r5: (verifier) the HEAD^2 and HEAD^3 guards have no isolating case (no change: no branch commit is judged when both parents are on the base, and a pull request merge ref is never an octopus)

## Blockers

None.

## Where to look

- `joharness.sh:lint_retire_outcome` — the walk.
