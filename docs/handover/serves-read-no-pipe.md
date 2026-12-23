---
workstream: serves-read-no-pipe
status: review
branch: claude/serves-read-no-pipe
pr: none
plan: serves-read-no-pipe
issue: 963
session: https://claude.ai/code/session_01J1YMK5QewWPytjzr2BA4ex
agent: sonnet
updated: 2026-12-23
next: Retire, open the pull request, finish, merge
---

## Goal

A plan with a `serves:` key never reads as `serves: all` (docs/plans/serves-read-no-pipe.md, issue 963).

## Decisions

- A1: confirmed — ci-graph-lint topic alone (the preamble of `.agents/harness/selftest.sh` up to `step "structure`, then `. .agents/harness/selftest/ci-graph-lint.sh`, print `$PASS`/`$FAIL`), 2026-12-23: the new case (plan over 1 MiB, `serves: 1`) is 175/0 with the here-string, 174/1 with the pipe restored.
- A2: confirmed for size only — `wc -c docs/plans/*.md`, 2026-12-23: largest plan 11581 bytes, under the pipe buffer; a race at that size was not measured.

## Review

- r1: (verifier) the new case's fixture was 900000 bytes, not over 1 MiB (fixed)
- r2: the `gr_field serves` read in the same function still piped into an early-exiting reader; consistency only, no behaviour change (fixed)
- r3: `joharness.sh:run_check` pipes into `grep -qE` and drops a large report, pre-existing and outside this item (wontfix: outside the Goal, #972)
- r4: A1 gave measured counts with no command (fixed)
- r5: (verifier) pass over 47bf3bf1..d5524291: the r2 edit has no failing test, as no input makes it observable (no change)

## Blockers

None.
