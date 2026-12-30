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
next: Retire, open the PR, finish and merge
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

- r1: /code-review: the line gave step 1 of Long run only; a stale `running <N>m` would keep the wider window (fixed: says what N covers and to push the real `next:` on return)
- r2: /code-review: the case matched the first printed line only (fixed: second case)
- r3: /code-review: `Where to look` named `review_recipe`, not `review_report` (fixed)
- r4: (verifier) no case guarded the commit-and-push-before-the-spawn half (fixed: needle covers `commit and`, new case on the `push` line)
- r5: (verifier) a push on return could land before the second `tree-state` and void the pass (fixed: the line orders tree-state first)
- r6: (verifier) pass over 6530f5ba22d1..2472ee950b13: clean (no change)

## Blockers

None.

## Where to look

- `joharness.sh:review_report` — prints the verifier line.
