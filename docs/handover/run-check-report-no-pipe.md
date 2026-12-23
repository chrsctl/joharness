---
workstream: run-check-report-no-pipe
status: in-progress
branch: manager/run-check-report-no-pipe
pr: none
plan: run-check-report-no-pipe
issue: 972
session: https://claude.ai/code/session_01J1YMK5kkRYepf4ubphKKQ3
agent: sonnet
updated: 2026-12-23
next: Edge review and verifier, then retire and open the pull request
---

## Goal

A passing check that carries a branch report prints it whatever its size (#972).

## Decisions

- A1: confirmed — the acceptance command printed `report dropped 0/100` with the here-string; the new case against origin/main's `run_check` printed `report dropped 20/20` (2026-12-23).
- A2: confirmed as unmeasured — no real check's output size was measured; the fix does not depend on it.
- Built without workers: a one-line change and one test case, less than a worker brief.

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:run_check` — the pipe.
