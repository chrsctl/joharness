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
- `manager.md` trimmed to fit its bound (10214 of 10279); `reading-budget.sh` untouched.

## Review

## Blockers

None.

## Where to look

- `docs/plans/direct-build-says-so.md` — scope and acceptance.
