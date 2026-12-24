---
workstream: printf-grep-q-sites
status: in-progress
branch: printf-grep-q-sites
pr: none
plan: printf-grep-q-sites
issue: 1007
session: https://claude.ai/code/session_01J1YMK6YhQDqJipjjv91e4i
agent: sonnet
updated: 2026-12-24
next: Rewrite the printf-into-grep-q sites in joharness.sh, then add the selftest topic
---

## Goal

A `printf` match never reads as "not found" under `pipefail` (issue 1007).

## Decisions

None yet.

## Rejected

None.

## Review

## Blockers

None.

## Where to look

- `joharness.sh:retire_outcome_stray` — the fixed form.
