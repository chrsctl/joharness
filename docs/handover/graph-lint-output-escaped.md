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
next: Verifier, then ci and verify, then retire and PR
---

## Goal

`ci` must not print workstream or plan text and file names holding bidi or C1
bytes raw (issue 1049).

## Decisions

- A1: confirmed — the new `agent: op`+U+202E case fails on origin/main's `joharness.sh` (8 of 8 new cases fail there, pass here).
- A2: confirmed — read every `lint_red`/`lint_warn` argument: joined lists use `, `, the cycle walk prints one line per call.
- Also escaped: the ledger ref and `curate_repairs` text in `plans on this branch` (file text, same section).
- Cases run with `core.quotePath=false`: with git's default the two diff-reading stages never list such a name.

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:lint_red` — the printer every finding passes.
- `joharness.sh:fast_lane_show` — the guard.
