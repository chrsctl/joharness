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
next: Commit the merge_ref_tip change and cases, run verify and the verifier, open the PR
---

## Goal

`ci` on refs/pull/N/merge must see a retired `plan: fast` claim and check the bound (issue 982).

## Decisions

- No workers: two small files, one sequential change.

## Blockers

None.

## Where to look

- `joharness.sh:fast_lane_ws` — the walk.
- `joharness.sh:merge_ref_tip` — the shared detection.
