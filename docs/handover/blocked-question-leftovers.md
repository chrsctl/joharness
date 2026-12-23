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
next: Re-pass the verifier over the fixes, /code-review, then pull request and finish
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

- r1: (verifier) the picked-up `question:` issue's "Else" bullet made the manager block on a moot question (fixed: decides whether it stands, as a recheck does)
- r2: (verifier) the recheck could take an older typed answer in `## Decisions` as the standing question's (fixed: only a line added after the last block commit)
- r3: (verifier) § Label at merge's `-G` search can hit a later copy whose parent `next:` is `Recheck:` (fixed: the hit whose parent holds the question)
- r4: (verifier) no needle pinned the `## Decisions` form the r66 search needs (fixed)
- r5: (verifier) absorbed-block and answered bullets never cleared `issue:` (fixed)
- r6: acceptance: the r52 case FAILS with the `[ -n "$sunasked" ] ||` guard deleted, and the new r53, r66, r68, r69 needles FAIL against the base's `manager-reference.md` (mutant worktree, `JOHARNESS_SELFTEST=always ./joharness.sh ci`, 2026-12-23: 6 failed) (no change)

## Blockers

None.
