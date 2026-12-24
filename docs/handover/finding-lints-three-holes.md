---
workstream: finding-lints-three-holes
status: in-progress
branch: manage/finding-lints-three-holes
pr: none
plan: finding-lints-three-holes
issue: 1028
session: https://claude.ai/code/session_01J1YMK6UXPNm7JX6oDuEVcs
agent: sonnet
updated: 2026-12-24
next: Confirm assumptions A1-A4, then fix the three holes with one selftest case each
---

## Goal

Three holes in how a branch's own workstream files are found (issue 1028): a
non-ASCII name reads as inherited, a retired `window` waiver is lost on a
merge ref, and a file first added in a merge commit escapes the finding lints.

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:lint_ws_in_diff`, `joharness.sh:bw_waived`, `joharness.sh:fin_own_ws`.
