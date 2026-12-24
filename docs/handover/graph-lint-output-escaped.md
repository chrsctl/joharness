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
next: Confirm A1/A2, write failing selftest cases, fix joharness.sh
---

## Goal

`ci` must not print workstream or plan text and file names holding bidi or C1
bytes raw (issue 1049).

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:lint_red` — the printer every finding passes.
- `joharness.sh:fast_lane_show` — the guard.
