---
workstream: retire-outcome-stacked-base
status: in-progress
branch: claude/retire-outcome-stacked-base
pr: none
plan: retire-outcome-stacked-base
issue: 983
session: https://claude.ai/code/session_01J1YMK6rYCmVjTTxCNrnikQ
agent: sonnet
updated: 2026-12-23
next: Re-pass the verifier and /code-review over the fix commit, then verify and retire
---

## Goal

A stacked pull request's merge ref must not red `retire outcome` or `fast lane` (issue 983).

## Decisions

- A1: confirmed — cases 29 and the fast-lane stacked case fail on origin/main's joharness.sh.
- A2: confirmed by GitHub's documented variable, unobserved here — `.github/workflows/ci.yml` sets `fetch-depth: 0`.
- The plan's base choice alone reds a stacked head that merged main: main's commits and files are excluded too (`lint_stacked_main`, `lint_from_main`), only when the chosen base is not main.

## Review

- r1: (verifier) stacked head that merged main reds on main's repaired deletes (fixed)
- r2: (verifier) same head: fast lane counts main's files (fixed)
- r3: (verifier) a promotion of main into another base answers for all of main (fixed)
- r4: (verifier) workstream file not updated in the code commit (fixed)

## Blockers

None.
