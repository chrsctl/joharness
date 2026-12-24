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
next: Retire, open the pull request, merge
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

- r1: (verifier) no defect in the changed lines (no change)
- r2: (verifier) `ci` graph lint prints workstream text and names raw, reaching a local-mode `finish` (wontfix: outside this plan, pre-existing, filed #1049)
- r3: (verifier) a lone byte 0x9B passes `fast_lane_show` (wontfix: outside this plan, which leaves its characters unchanged, filed #1050)
- r4: (verifier) a name git quotes (ESC) is dropped by `gr_docs`, so the ADDS gate passes it (wontfix: pre-existing, filed #1047)
- r5: /code-review (high) on origin/main...dca23fa5: no bug added or made worse (no change)
- r6: a local-mode `finish` prints uncommitted paths raw (wontfix: outside this plan, pre-existing, filed #1050)
- r7: `feedback <path>` prints merged finding text raw (wontfix: outside this plan, pre-existing, filed #1050)

## Blockers

None.

## Where to look

- `joharness.sh:fast_lane_show` — the guard every surface goes through.
