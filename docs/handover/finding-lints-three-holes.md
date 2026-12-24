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
next: Run verify, verifier and review, then finish
---

## Goal

Three holes in how a branch's own workstream files are found (issue 1028): a
non-ASCII name reads as inherited, a retired `window` waiver is lost on a
merge ref, and a file first added in a merge commit escapes the finding lints.

## Decisions

- A1: confirmed — the new `review.sh` case reds without the fix (run against origin/main's `joharness.sh`, `./joharness.sh ci`, 2026-12-24).
- A2: confirmed — same run, the `broken-windows.sh` merge ref case reds.
- A3: confirmed — same run, the three merge-commit add cases red.
- A4: confirmed — scratch repo, git 2.43.0: `log --merges --diff-merges=combined --diff-filter=A` lists only files new against every parent (an `AM` file is left out).
- `bw_waived` adds a second list (tip, merge-base with `lint_base_ref`) rather than moving the first: a stacked base's live waivers stay counted.

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:lint_ws_in_diff`, `joharness.sh:bw_waived`, `joharness.sh:fin_own_ws`.
