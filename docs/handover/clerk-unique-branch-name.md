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
next: Re-pass over the fix, then retire and finish
---

## Decisions

- A1: confirmed — `role_free_name` rev-parses only refs present.
- A2: confirmed — readers match `clerk-[0-9]*`; `clerk-noop-*` stays outside it.
- A3: confirmed — `role_twin_run` takes the first row under `LC_ALL=C sort`; time comes first in the name, so the earlier cut sorts first.
- clerk.md: 16674 bytes, under the 17831 bound (`wc -c`, 2026-12-23); reading-budget.sh not edited.

## Review

- r1: (verifier) a --twin re-run with the pull request open empties it (fixed: never once open)
- r2: (verifier) a re-run after the merge reads TWIN no row, losing verdict comments (fixed: same bound)
- r3: (verifier) the duplicate-plan drop read a stale origin/main (fixed: fetch first)
- r4: (verifier) no plan left with a pull request open closed nothing (fixed: close it)
- r5: (verifier) dropping a whole multi-issue plan lost its other issue (fixed: drop the issue)
- r6: (verifier) the two-names case needs one second to test the suffix (fixed: shape case)

## Blockers

None.
