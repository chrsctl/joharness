---
workstream: finding-lints-stacked-quoted
status: in-progress
branch: manage/finding-lints-stacked-quoted
pr: none
plan: finding-lints-stacked-quoted
issue: 1012
session: https://claude.ai/code/session_01J1YMK4keT1ifaVgWWKUPSM
agent: sonnet
updated: 2026-12-24
next: Confirm A1-A3, then fix joharness.sh and add cases in selftest/review.sh
---

## Goal

Issue 1012: a branch answers for its own review findings, and for all of them —
stacked merge ref, retired file on a merge ref, non-ASCII workstream name.

## Decisions

## Review

## Blockers

None.

## Where to look

- `joharness.sh:lint_finding_markers` — and `_ids`, `_routes`, `lint_ws_content`, `fb_workstream`.
