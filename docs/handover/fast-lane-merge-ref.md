---
workstream: fast-lane-merge-ref
status: in-progress
branch: claude/fast-lane-merge-ref
pr: none
plan: fast-lane-merge-ref
issue: 982
session: https://claude.ai/code/session_01J1YMK3W4L7kZydE8SdeJuT
agent: sonnet
updated: 2026-12-23
next: Run verify and the verifier, record review, retire and open the PR
---

## Goal

`ci` on refs/pull/N/merge must see a retired `plan: fast` claim and check the bound (issue 982).

## Decisions

- No workers: two small files, one sequential change.
- A1: confirmed — both new merge-ref cases FAIL with origin/main's `joharness.sh` (`JOHARNESS_SELFTEST=always ./joharness.sh ci`, 2026-12-23).
- A2: confirmed — the five conditions sat inline in `lint_retire_outcome`; moved unchanged into `merge_ref_tip`.
- A3: confirmed — the 3-file merge-ref case counts exactly 3, `fast_lane_paths` untouched.

## Blockers

None.

## Where to look

- `joharness.sh:fast_lane_ws` — the walk.
- `joharness.sh:merge_ref_tip` — the shared detection.
