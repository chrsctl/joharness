---
workstream: show-infile-text
status: in-progress
branch: manage/show-infile-text
pr: none
plan: show-infile-text
issue: 1041
session: https://claude.ai/code/session_01J1YMK3p82A6VHsesZAZt7J
agent: sonnet
updated: 2026-12-24
next: Run verify and the verifier pass, record findings, then retire and open the pull request
---

## Goal

No ESC, C1 or bidi byte from inside a workstream file, or from its name, may
reach the terminal through the finding lints, `review` or `finish` (issue 1041).

## Decisions

- A1: confirmed — the new `finding ids`/`verdicts`/`routes` cases fail on the unfixed `joharness.sh`.
- A2: confirmed — the new `review` pr-edge and re-pass cases fail unfixed.
- A3: confirmed — the new `promotion before retire` case fails unfixed.
- `agent:` is guarded once, in `review_tier` (its only caller is `review_report`), not at each of its prints.
- Unfixed `./joharness.sh ci` (2026-12-24, fix stashed): 5930 passed, 35 failed; fixed: 5965 passed, 0 failed.

## Review

## Blockers

None.

## Where to look

- `joharness.sh:fast_lane_show` — the guard every surface goes through.
