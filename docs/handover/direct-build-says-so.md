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
next: Verify, verifier at sonnet, then retire and open the PR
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

## Blockers

None.

## Where to look

- `docs/plans/direct-build-says-so.md` — scope and acceptance.
