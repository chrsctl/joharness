---
workstream: repass-main-merge-ref
status: in-progress
branch: claude/repass-main-merge-ref
pr: none
plan: repass-main-merge-ref
issue: 1011
session: https://claude.ai/code/session_01J1YMK4AswEaNqBFJnPtVnY
agent: sonnet
updated: 2026-12-24
next: Add the failing selftest case, then fix joharness.sh:review_repass_owed
---

## Goal

A verifier re-pass that is owed must show on a `main`-based merge ref too
(issue 1011).

## Decisions

## Review

## Blockers

None.

## Where to look

- `joharness.sh:review_repass_owed`, `joharness.sh:merge_ref_tip`
- `.agents/harness/selftest/review.sh`, stacked merge ref section
