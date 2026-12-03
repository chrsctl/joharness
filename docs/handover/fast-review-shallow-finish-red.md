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
next: Selftest green + fails without the fix, then verifier at haiku, ci, finish, PR
---

## Goal

Three fixes from the gx report (#798, F1-F3) that cost gx managers ~3 h on
2026-12-02/03. `./joharness.sh review` spins for tens of minutes in a shallow
cloud checkout. `finish` runs a 45-90 min local-check after `ci` already
failed. The `finding verdicts` hint prints a form `fb_marker` rejects.

## Decisions

- A shallow root maps nothing in fb_fix_map: its real change is unknown, and
  reading it as the whole tree is what made the walk explode. Blind beats
  everything. Measured in gx: `feedback` 300 s+ (timeout) -> 21 s.
- `review_prior` returns before `fb_collect` on an empty diff: it only ever
  prints files in the diff.
- `checks_gate` skips local-check on any red before it, the shellcheck-SKIPPED
  red included: none of those can certify.

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:fb_fix_map` — a shallow root diffs as the whole tree.
- `joharness.sh:review_prior` — runs fb_collect before knowing the diff.
- `joharness.sh:checks_gate` — local-check after `ci: FAILED`.
- `joharness.sh:lint_finding_markers` — the hint text.
