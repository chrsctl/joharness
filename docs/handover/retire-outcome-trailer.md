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

- Fail-without-fix: base joharness.sh gives FAIL on cases 1, 3, 5, 7, 8 of topic retire-outcome; selftest with fix: 4658 passed, 0 failed

## Review

- r1: (verifier) rename of a plan reads as a delete, false red (wontfix: spec says deleted path; renames of plans are not a queue operation here)
- r2: (verifier) two plan deletes in one commit judged once (no change: one trailer per commit covers both, spec per commit)
- r3: (verifier) trailer key case-insensitive, empty value worded as missing (wontfix: acceptable, spec-aligned)
- r4: (verifier) refute cases could pass vacuously (no change: case 1 proves the stage runs and prints; cases 3/5 expect text)
- r5: (verifier) no case for no-merge-base skip (wontfix: copies lint_plans_in_diff's identical branch)
## Blockers

None.

## Where to look

- `joharness.sh:lint_retire_outcome` — the new stage.
