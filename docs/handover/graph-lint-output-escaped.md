---
workstream: graph-lint-output-escaped
status: in-progress
branch: claude/graph-lint-output-escaped
pr: none
plan: graph-lint-output-escaped
issue: 1049
session: https://claude.ai/code/session_01J1YMK7Z13kLbM4zuxn1gua
agent: sonnet
updated: 2026-12-24
next: Merge origin/main, ci, retire and PR
---

## Goal

`ci` must not print workstream or plan text and file names holding bidi or C1
bytes raw (issue 1049).

## Decisions

- A1: confirmed — the new `agent: op`+U+202E case fails on origin/main's `joharness.sh` (10 of 10 new cases fail there, pass here: `ci-graph-lint` + `clerk` topics in a scratch clone, 2026-12-24).
- A2: confirmed — read every `lint_red`/`lint_warn` argument: joined lists use `, `, the cycle walk prints one line per call.
- Also escaped: the ledger ref and `curate_repairs` text in `plans on this branch` (file text, same section).
- Cases rely on `joharness.sh` setting `core.quotePath=false` (#1055, merged here): without it the diff-reading stages never list such a name.

## Rejected

## Review

- r1: (verifier) no case covered the base-branch ledger escape, also /code-review (fixed: case added; reverting that line fails it)
- r2: (verifier) `broken windows` prints a bidi file name raw, `ci_churn` the same; /code-review adds `retro reads` cells (wontfix: pre-existing, the plan's Out of scope, filed #1056)
- r3: (verifier) under default `core.quotePath` a bidi-named plan is not listed by `plans on this branch` or `ship scope` (no change: pre-existing, and #1055, merged while this was built, sets the setting)
- r4: (verifier) a dangling symlink with a C1 name prints raw shell errors (wontfix: pre-existing, filed #1056)
- r5: /code-review: the measured case count named no command or date (fixed)
- r6: (verifier) the base-ledger case moved `origin/main`, so the reset left the bidi fixture in `$lwork` for `clerk` (fixed)
- r7: (verifier) the A1 case count was stale, 10 not 8 (fixed)
- r8: (verifier) no case reds if the fixture reset goes back to `origin/main` (no change: fixture hygiene, no behaviour of `ci`)
- r9: (verifier) pass over fdd68488..9b1fe419: 2 findings (no change)
- r10: (verifier) pass over 9b1fe419..cba44c66: 1 findings (no change)

## Blockers

None.

## Where to look

- `joharness.sh:lint_red` — the printer every finding passes.
- `joharness.sh:fast_lane_show` — the guard.
