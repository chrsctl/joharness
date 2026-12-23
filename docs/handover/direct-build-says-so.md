---
workstream: direct-build-says-so
status: in-progress
branch: claude/direct-build-says-so
pr: none
plan: direct-build-says-so
issue: 948
session: https://claude.ai/code/session_01J1YMK6nbKjGW8yjV3HPYWz
agent: sonnet
updated: 2026-12-23
next: Record the last pass, merge origin/main, retire, open the PR
---

## Goal

Issue 948: a reader of the issue list can tell "being built", "fixed without a
clerk" and "missed" apart; the clerk plans no issue a running build settles.

## Decisions

- A1: confirmed — `clerk.md` "minus footed comments", `orchestrated.md` "A footed comment answers", `clerk-sweep.md` "A footed comment is".
- A2: confirmed — `joharness.sh:issue_verdict` rejects a comma; the plan's list goes through `issue_list_verdict`.
- A3: confirmed — `joharness.sh:clerk_issue_nums` greps `docs/plans` on every unmerged origin ref.
- A4: confirmed — `grep -rn 'Link the issue' .claude .agents/docs` named `manager.md` and `manager-reference.md` only.
- No workers: six coupled doc edits, briefing one costs more than writing them.
- `manager.md` trimmed to fit its bound (10214 of 10279, `wc -c .claude/commands/manager.md`, 2026-12-23); `reading-budget.sh` untouched.

## Review

- r1: § Plan issue counts a `planned` hit from an abandoned branch or this plan's own stem elsewhere as another plan's, so M could be left open and unplanned (fixed)
- r2: § Plan issue's reason for ignoring `claimed` omits live sessions' claims (fixed)
- r3: a direct build posts nothing on an issue holding an old footed `clerk:` comment such as `STILL RED` (no change: the plan's rule; `clerk: STILL RED` then stays the last state shown until the pull request's link comment)
- r4: (verifier) `planned : UNREADABLE` read as "not listed" (fixed)
- r5: (verifier) `clerk` does not fetch, so `planned` can be stale (fixed)
- r6: byte figure in Decisions names no command or date (fixed)
- r7: (verifier) its first `ci` run timed out with `JOHARNESS_CHECKS=local` set (no change: three of this session's `ci` runs with that variable set finished, 2026-12-23; the unset run passed too)
- r20: (verifier) pass over 445cf7ce..69eceeff: 3 findings (no change)
- r21: (verifier) pass over 69eceeff..3da7136e: 5 findings (no change)
- r8: (verifier) shallow clone: `clerk` prints no `planned` line and the issue was added (fixed)
- r9: (verifier) a failed fetch left stale lists trusted (fixed)
- r10: (verifier) the named `git grep` could not show an abandoned or claiming branch (fixed)
- r11: (verifier) no needle failed without the r1-r9 fixes (fixed)
- r12: (verifier) `/who` on a `claimed` hit goes past the plan's "`claimed` does not count" (no change: deliberate, a live session's direct build would otherwise be built twice)
- r22: (verifier) pass over 3da7136e..705fd5a5: 4 findings (no change)
- r16: (verifier) branch behind `origin/main` (no change: merged before the pull request)
- r13: (verifier) no needle for the own-stem, `UNREADABLE` or `git grep` text (fixed)
- r14: (verifier) the `git grep` reads merged refs, whose stale plan copies can read as another plan's (no change: errs to `Refs`, never to a second plan)
- r15: (verifier) `abandoned` is read per branch in the rule, per file in `clerk` (no change: a branch carries one workstream file of its own)
- r23: (verifier) pass over d8fe8b9c..6cc72c9b: 3 findings (no change)
- r17: (verifier) r22 counted 4 findings with three listed (fixed)
- r18: (verifier) the `git grep` needle pinned only its prefix (fixed)
- r19: (verifier) `next:` still named a finished pass (fixed)
- r24: (verifier) pass over 6cc72c9b..5ab05c24: 2 findings (no change)
- r25: (verifier) the needles leave the command's ref list and `\b` unpinned (no change: a needle pins phrases; pinning every token of the command costs more than it catches)
- r26: (verifier) r16 named a merge not yet made (no change: made in the next commit)

## Blockers

None.

## Where to look

- `docs/plans/direct-build-says-so.md` — scope and acceptance.
