---
workstream: blocked-question-leftovers
status: in-progress
branch: claude/blocked-question-leftovers
pr: none
plan: blocked-question-leftovers
issue: 992
session: https://claude.ai/code/session_01J1YMK5Nq3jRHRskwKNofPY
agent: sonnet
updated: 2026-12-23
next: Build the plan's Scope bullets, needles first, then verify and verifier
---

## Goal

Close the points `blocked-question-has-an-item` left open (issue 992), all but r54.

## Decisions

- A1: confirmed — topic run with the `[ -n "$sunasked" ] ||` guard deleted: before this change no case failed it (clerk's run); now `and not UNASKED as well` FAILS (`JOHARNESS_SELFTEST=always ./joharness.sh ci` on a mutant worktree, 2026-12-23).
- A2: confirmed — § Question's closing cases are all the manager's; orchestrator-reference.md § Release writes only `status: abandoned`.
- A3: confirmed — the typed-answer bullet writes `next:` and pushes, no `Orchestrator relays the ` subject.
- A4: confirmed — `question_recheck` refuses only the `product: human-review label on PR` text, so a block held by a freeze with `rests:` is still rechecked.
- orchestrated.md (outside `scope:`) gets one clause naming the § Question exception, else its "only a human removes it" contradicts the new rule.

## Review

## Blockers

None.
