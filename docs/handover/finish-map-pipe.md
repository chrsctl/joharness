---
workstream: finish-map-pipe
status: in-progress
branch: claude/finish-map-pipe-985
pr: none
plan: finish-map-pipe
issue: 985
session: https://claude.ai/code/session_01J1YMK4cVJTSGMVQ3HVcdtd
agent: sonnet
updated: 2026-12-23
next: Run ci and verify, verifier review, open PR, retire, merge
---

## Goal

`finish` must fail a branch that broke a `file:symbol` map reference when the
file is large (issue 985).

## Decisions

- A1: confirmed — the new map.sh case FAILS with the old line, passes with the
  new one (one-topic run of selftest/map.sh, 2026-12-23).
- A2: confirmed — `joharness.sh:set -uo pipefail`.
- No worker: one line plus one case, built in the manager.

## Rejected

## Review

- r1: (verifier) clean pass: no findings on e28110e; new case red on the old line (no change)
- r2: (verifier) `retire_outcome_stray` pipes `git log` into `grep -qi`, same shape; outside this item (wontfix: outside the plan scope, #994)

## Blockers

None.

## Where to look

- `joharness.sh:finish_map` — the `broken*` arm.
