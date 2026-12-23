---
workstream: dispatch-park-beside-case-tie
status: in-progress
branch: claude/dispatch-park-beside-case-tie
pr: none
plan: dispatch-park-beside-case-tie
issue: 997
session: https://claude.ai/code/session_01J1YMK4jzVruUHQD3AfpUVQ
agent: sonnet
updated: 2026-12-23
next: Open the PR, retire files, finish and merge
---

## Goal

Plan `docs/plans/dispatch-park-beside-case-tie.md`: stop the case "a park on another issue is named beside it" flipping on a minute rollover (issue 997).

## Decisions

- A1: confirmed — `dispatch_defect_state` calls `now_s now` (joharness.sh:9828).
- A2: confirmed — 2026-12-23, `now_s` adding call n * 60 s, `JOHARNESS_SELFTEST=always ./joharness.sh ci`: with the change the case PASSES (5693 passed, 6 failed), without it FAILS (5692 passed, 7 failed); other reds are the skew's. `joharness.sh` restored. That the flip caused the observed failure stays inferred.
- A3: confirmed — same runs, park-s at 1h is named.
- Clean tree, 2026-12-23: `ci` 5699 passed, 0 failed, 1 skipped; `verify` 6 passed, 0 failed.
- The temporary skewed clock in `joharness.sh` stays uncommitted.

## Rejected

## Review

- r1: (verifier) skewed-clock results not recorded here (fixed: this section). Code clean; no later case reads the park's age.
- r2: /code-review (high) on the diff: no findings (no change)

## Blockers

None.

## Where to look

- `.agents/harness/selftest/dispatch-park.sh:a park on another issue is named beside it`
