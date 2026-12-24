---
workstream: docs-names-non-ascii
status: in-progress
branch: manage/docs-names-non-ascii
pr: none
plan: docs-names-non-ascii
issue: 1053
session: https://claude.ai/code/session_01J1YMK75Tq2VmKr9LKBmWDB
agent: sonnet
updated: 2026-12-24
next: Verifier pass over the test-case commit, run ci and verify, then finish
---

## Goal

Plan docs-names-non-ascii: non-ASCII and non-UTF-8 names under docs/ read and printed correctly.

## Decisions

- A1-A6 confirmed or acted on: A1 A2 A5 by the new release and ci-graph-lint cases, A3 by `printf "a\377.md\n" | LC_ALL=C.UTF-8 grep -E "\.md$"` (binary file matches, 2026-12-24), A4 by the retro case, A6 not re-run (no code depends on it).
- queue-context.sh queue_files greps also run under LC_ALL=C: the 0x9B acceptance case needs the name listed.

## Review

- r1: (verifier) requirement `needs:` on a non-ASCII stem was dropped by queue-context.sh (fixed)
- r2: (verifier) `next_names`, `retro_queue_block`, `release_edge` cut a non-ASCII stem, so a block naming it never matched (fixed)
- r3: (verifier) bidi escaping of retro, audit, dispatch and `release --human` rows had no case (fixed)
- r4: (verifier) dispatch and release hook-output readers lose a non-UTF-8 plan's rows under a UTF-8 locale (wontfix: outside this plan's Scope list and ci refuses new such names; filed as plan non-utf8-dispatch-rows)
- r5: (verifier) retro_queue_block and release_edge had no non-ASCII case (fixed)
- r6: (verifier) pass over 20ddd281..fbcdf47f: 2 findings (no change)

## Blockers

None.

## Where to look

- joharness.sh:release_report
