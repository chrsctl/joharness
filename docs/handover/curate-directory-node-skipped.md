---
workstream: curate-directory-node-skipped
status: in-progress
branch: manage/curate-directory-node-skipped
pr: none
plan: curate-directory-node-skipped
issue: 1064
session: https://claude.ai/code/session_01J1YMK4z2qwZyZ3fc4vsKAK
agent: sonnet
updated: 2026-12-24
next: run verifier, record review, retire, open PR
---

## Goal

`curate` must not hand a directory plan node (or a symlink to one) to `awk`
(issue 1064).

## Decisions

- A1: confirmed — topic run with gawk 5.2.1 and the guards removed: `no gawk
  warning`, `no raw C1 bytes` FAIL (2026-12-24)
- A2: confirmed — same run under mawk: `no read error` FAILs, and the plan
  count includes the nodes (2026-12-24)
- A3: confirmed — `ci-graph-lint.sh` `directory node` cases for issue 1061
  assert graph lint names plans nodes escaped

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:cmd_curate` — three loops.
