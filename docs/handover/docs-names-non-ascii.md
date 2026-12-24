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
next: Merge origin/main, retire, PR, finish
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
- r4: (verifier) dispatch and release hook-output readers lose a non-UTF-8 plan's rows under a UTF-8 locale (fixed)
- r5: (verifier) retro_queue_block and release_edge had no non-ASCII case (fixed)
- r6: (verifier) pass over 20ddd281..fbcdf47f: 2 findings (no change)
- r7: (verifier) the retro_queue_block case's next: also named the open stem `waits`, so it was red and did not discriminate (fixed)
- r8: (verifier) r4 was deferred as out of scope, but the plan's release rows bullet covers it (fixed)
- r9: (verifier) pass over fbcdf47f..6ee0791d: 2 findings (no change)
- r10: (verifier) under gawk, release_write's awk missed a non-UTF-8 plan row, so `release <branch>` refused it (fixed)
- r11: (verifier) a commit landed while the pass's ci run was live; the tree hash is unchanged (no change: empty commit)
- r12: (verifier) pass over 6ee0791d..270f6b32: 2 findings (no change)
- r13: (verifier) the release <branch> case is green without the fix under mawk (wontfix: mawk matches the bytes itself, so only gawk can show it; red there, run 2026-12-24 with `PATH` holding gawk 5.2.1, and the case comment says so)
- r14: (verifier) pass over 1ff1af12..eafe361f: 1 finding (no change)

## Blockers

None.

## Where to look

- joharness.sh:release_report
