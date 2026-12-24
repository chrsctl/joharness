---
workstream: retire-outcome-odd-paths
status: in-progress
branch: claude/retire-outcome-odd-paths
pr: none
plan: retire-outcome-odd-paths
issue: 1000
session: https://claude.ai/code/session_01J1YMK6HYbF9Am5V2xaHyGm
agent: sonnet
updated: 2026-12-24
next: Run ci, then finish: PR, retire, merge
---

## Goal

Plan `retire-outcome-odd-paths`: `retire outcome` judges a plan delete whatever
its file name and prints no branch file name raw.

## Decisions

- A1 confirmed — cases 42 and 44 red on unfixed code: a quoted plan name was not judged.
- A2 confirmed — case 43 red on unfixed code: code path printed with its escape byte.
- Plan list read with a NUL loop, not `grep -z`: no new GNU dependency.

## Review

- r1: (verifier) a `'` in a plan name ended the quoting of the repair command the hint prints; on origin/main too; also /code-review (fixed: quote shows as `?`; case 45)
- r2: (verifier) the `Outcome:` trailer value printed with its control bytes; on origin/main too; also /code-review (fixed: through fast_lane_show; case 46)
- r3: /code-review: `fast_lane_show` leaves UTF-8 C1 and bidi characters raw (wontfix: guard shared by several checks, outside this item; #1021)
- r4: (verifier) re-pass over the r1 and r2 fix commits: clean (no change)

## Blockers

None.

## Where to look

- `joharness.sh:lint_retire_outcome`.
