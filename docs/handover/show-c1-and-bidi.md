---
workstream: show-c1-and-bidi
status: in-progress
branch: claude/show-c1-and-bidi
pr: none
plan: show-c1-and-bidi
issue: 1021
session: https://claude.ai/code/session_01J1YMK6Ta63b3SFCJB16qxt
agent: sonnet
updated: 2026-12-24
next: Read the two-topic selftest results (with and without the fix), then ci, verify, verifier, retire, merge
---

## Goal

A branch file name printed by `fast lane`, the finding lints or `review` must
not reorder or control the terminal (issue 1021).

## Decisions

- A1: confirmed — `od -c` of the old guard on a name with U+202E and U+009B left both (rerun as the unfixed selftest copy)
- A2: confirmed — `lint_fast_lane` printed `$fast` unguarded at cc561b9a

## Review

## Blockers

None.
