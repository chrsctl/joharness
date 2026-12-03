---
workstream: fast-review-shallow-finish-red
status: in-progress
branch: claude/fast-review-shallow-finish-red
pr: none
plan: fast
issue: none
session: https://claude.ai/code/session_01J1YMK6fNVWZ8VUaMKy92Jr
agent: opus
updated: 2026-12-03
next: Fix review_prior/fb_fix_map shallow roots, checks_gate local-check after red, verdict hint; selftests; verifier
---

## Goal

Three fixes from the gx report (#798, F1-F3) that cost gx managers ~3 h on
2026-12-02/03. `./joharness.sh review` spins for tens of minutes in a shallow
cloud checkout. `finish` runs a 45-90 min local-check after `ci` already
failed. The `finding verdicts` hint prints a form `fb_marker` rejects.

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:fb_fix_map` — a shallow root diffs as the whole tree.
- `joharness.sh:review_prior` — runs fb_collect before knowing the diff.
- `joharness.sh:checks_gate` — local-check after `ci: FAILED`.
- `joharness.sh:lint_finding_markers` — the hint text.
