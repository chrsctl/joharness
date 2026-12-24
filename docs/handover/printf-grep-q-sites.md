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
next: Record review and verifier findings, route the pre-existing sites, rerun ci, run verify, finish
---

## Goal

A `printf` match never reads as "not found" under `pipefail` (issue 1007).

## Decisions

- A1: confirmed — the plan's command printed 141 (2026-12-24, this container).
- A2: confirmed — `grep -n '^set ' joharness.sh` prints `set -uo pipefail`.
- A3: confirmed — bash appends one newline. The three `printf '%s'` sites (no newline) keep their answer: two patterns need a character, the third searches a non-empty stem.
- Built here, no worker: one mechanical edit and one topic file.

## Rejected

None.

## Review

- r1: ci shellcheck SC2143 red on the filter-in-the-middle line (fixed: one grep, no pipe)
- r2: checker missed `LC_ALL=C grep`, `command grep`, `egrep`, `|&`, `-m 1 -q` (fixed: regex widened, two planted cases)

## Blockers

None.

## Where to look

- `joharness.sh:retire_outcome_stray` — the fixed form.
