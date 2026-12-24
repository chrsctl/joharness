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
next: Run ci and verify, then verifier, then finish
---

## Goal

Issue 1012: a branch answers for its own review findings, and for all of them —
stacked merge ref, retired file on a merge ref, non-ASCII workstream name.

## Decisions

- A1: confirmed — new case "stacked: the base's findings leave ... green" reds all three without the fix.
- A2: confirmed — same case reds `finding routes` without the fix.
- A3: confirmed — "a non-ascii workstream name owes a re-pass" fails without the fix.
- `lint_ws_content` and `fin_own_ws` take the tip and main as optional arguments, passed by
  the three lints only: `lint_plans_in_diff`, `fin_promote`, `bw_waived` keep their answers.
  The walk ends at `merge_ref_tip`, so a merge ref answers as the branch head does.

## Review

## Blockers

None.

## Where to look

- `joharness.sh:lint_finding_markers` — and `_ids`, `_routes`, `lint_ws_content`, `fb_workstream`.
