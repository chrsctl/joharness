---
workstream: retire-outcome-trailer-paragraph
status: in-progress
branch: claude/retire-outcome-paragraph
pr: none
plan: retire-outcome-trailer-paragraph
issue: 871
session: https://claude.ai/code/session_01J1YMK5VXshmGqCCgVVKaNQ
agent: sonnet
updated: 2026-12-06
next: Wait for ci+verify (case 9), verifier review, retire commit (Outcome in final trailer paragraph), ci, finish
---

## Goal

Make `ci` name a stray-paragraph `Outcome:` line, and show the commit shape in plans.md.

## Decisions

- A1: confirmed — `lint_retire_outcome` uses `%(trailers:key=Outcome…)` (joharness.sh).
- A2: confirmed — `run_check "retire outcome" lint_retire_outcome` at joharness.sh:794.

## Review

## Blockers

None.

## Where to look

- `joharness.sh:lint_retire_outcome`
