---
workstream: clerk-verdict-per-issue
status: in-progress
branch: clerk-verdict-per-issue
pr: none
plan: clerk-verdict-per-issue
issue: 892
session: https://claude.ai/code/session_01J1YMK5Eu4oox7iiHWyoij9
agent: sonnet
updated: 2026-12-22
next: Retire, open the pull request, finish, merge
---

## Goal

A clerk counted an issue into its batch, gave it no verdict and ended with
`clerk-noop` (issue 892, finding 1). The pass must check one verdict per
counted issue before either route ends.

## Decisions

- A1: confirmed — `.claude/commands/clerk.md` §4 on the merge base goes straight to "No plans written = no pull request"; no verdict check.
- A2: confirmed — `joharness.sh:cmd_clerk` prints "reads no GitHub: git only".
- Consumer check (2026-12-22): scratch consumer bootstrapped from this head, `./joharness.sh ci` = `ci: pass`, `grep -c UNDECIDED .claude/commands/clerk.md` = 1.
- Bound raised 14415 -> 16210 (`wc -c`, 2026-12-22): the rule must be in the file the clerk reads.

## Rejected

## Review

- r1: (verifier) "Both routes then go on" dropped the plan's "as today", reading as merge past a red gate (fixed)
- r2: (verifier) needles did not pin the check's position or the first sentence (fixed)
- r3: (verifier) pass over 6b752148..6dbd7118: 3 findings (no change)
- r4: (verifier) "as today" names nothing in a status-quo doc and leaves "still merged" beside "leave it open" (fixed)
- r5: (verifier) no needle fails when the gate clause or the failed-read limit goes (fixed)
- r6: (verifier) byte count dated a day early (fixed)
- r7: (verifier) pass over f5ea4b6d..05fe1d9c: 1 findings (no change)
- r8: (verifier) no commit message says why the clerk.md bound was raised (no change: reason is in the comment above the bound; the retire commit message states it)

## Blockers

None.

## Where to look

- `.claude/commands/clerk.md` — §4, both routes start there.
- `.agents/harness/selftest/reading-budget.sh` — `rb_bound clerk.md`.
