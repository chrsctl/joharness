---
workstream: churn-warning-names-the-record
status: in-progress
branch: manage/churn-warning-names-the-record
pr: none
plan: churn-warning-names-the-record
issue: none
session: https://claude.ai/code/session_01J1YMK6pbNyN4JHroNfJzxz
agent: sonnet
updated: 2026-12-24
next: ci is running on f64d1480 after merging main; when green, retire again, run finish, open PR, merge
---

## Goal

The `== churn` warning names no record form; make it print the
`Churn-research:` trailer (plan of the same stem).

## Decisions

- A1: confirmed — only the ceiling branch of `ci_churn` printed the trailer form; the record line names the trailer only once a record exists.
- A2: confirmed — `churn_top` calls `apply` whether or not `rec` is set, so `LOOP?` in dispatch honours the trailer.
- Built directly, no worker: five lines in two files, smaller than a worker prompt.

## Rejected

- None.

## Review

- r1: warning did not say the commit must touch the path, ceiling message neither (verifier) (fixed)
- r2: neither message said the trailer sits in the last paragraph, so a later attribution paragraph drops it silently (verifier) (fixed)
- r3: "last paragraph" alone is not enough, prose in that paragraph hides the trailer (verifier) (fixed)
- r4: ceiling message read "trailers: trailer" (verifier) (fixed)
- r5: (verifier) pass over f34704f1..b00aa663: 2 findings (no change)
- r6: (verifier) pass over b00aa663..4322d91d: 2 findings (no change)
- r7: (verifier) pass over 4322d91d..61c49ecb: 0 findings (no change)

## Blockers

None.

## Where to look

- `joharness.sh:ci_churn` — both messages.
