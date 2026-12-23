---
workstream: clerk-unique-branch-name
status: in-progress
branch: claude/clerk-unique-branch-name
pr: none
plan: docs/plans/clerk-unique-branch-name.md
issue: 907
session: https://claude.ai/code/session_01J1YMK32ugwZHSadtVzXAFr
agent: sonnet
updated: 2026-12-23
next: Wait for ci on the merged head, then retire, open the PR, finish
---

## Decisions

- A1: confirmed — `role_free_name` rev-parses only refs present.
- A2: confirmed — readers match `clerk-[0-9]*`; `clerk-noop-*` stays outside it.
- A3: confirmed — `role_twin_run` takes the first row under `LC_ALL=C sort`; time comes first in the name, so the earlier cut sorts first.
- clerk.md: 16919 bytes, under the 17831 bound (`wc -c`, 2026-12-23); reading-budget.sh not edited.

## Review

- r1: (verifier) a --twin re-run with the pull request open empties it (fixed: never once open)
- r2: (verifier) a re-run after the merge reads TWIN no row, losing verdict comments (fixed: same bound)
- r3: (verifier) the duplicate-plan drop read a stale origin/main (fixed: fetch first)
- r4: (verifier) no plan left with a pull request open closed nothing (fixed: close it)
- r5: (verifier) dropping a whole multi-issue plan lost its other issue (fixed: drop the issue)
- r6: (verifier) the two-names case needs one second to test the suffix (fixed: shape case)
- r12: (verifier) pass over 75ef960f..51921c77: 4 findings, r7-r10 with r11 (no change)
- r7: (verifier) re-pass: a dropped multi-issue duplicate queued one defect twice (fixed: issues move to the base plan)
- r8: (verifier) re-pass: "no plan left" lost a §3 edit (fixed: empty diff)
- r9: (verifier) re-pass: clerk.md byte count stale in Decisions (fixed)
- r10: (verifier) re-pass: no case pinned the prose rules (fixed: needles in role.sh)
- r11: (verifier) re-pass: "merge it if it moved" skips a merge after an earlier fetch (fixed: if HEAD lacks it)
- r13: (verifier) pass over 51921c77..bad5c786: 1 finding, r14 (no change)
- r14: (verifier) re-pass: a dropped duplicate lost its Issue remainder lines (fixed: they move with the number)
- r15: (verifier) pass over bad5c786..6f7fe0b9: 0 findings; byte count in Decisions corrected (no change)

## Blockers

None.
