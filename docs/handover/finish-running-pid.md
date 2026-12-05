---
workstream: finish-running-pid
status: in-progress
branch: claude/finish-running-pid
pr: none
plan: finish-running-pid
issue: 852
session: https://claude.ai/code/session_01J1YMK4Y3fDzsvkY4Y6crTe
agent: sonnet
updated: 2026-12-05
next: run selftest, ci, verify, review, open PR
---

## Goal

Put finish's pid on the local-check running line (plan docs/plans/finish-running-pid.md).

## Decisions

- A1: confirmed — one hit of the printf in joharness.sh.
- A2: confirmed — selftest sed matches `running .* progress: tail -f`.
- A3: confirmed — `$$` is the main shell pid, held as `$!` by the selftest.

## Review

- r1: (verifier) clean pass, no defects; minor note: ps args check assumes literal `joharness.sh finish` argv (no change)

## Blockers

None.

## Where to look

- `joharness.sh` check-start printf.
