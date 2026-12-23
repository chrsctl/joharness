---
workstream: blocked-question-leftovers
status: review
branch: claude/blocked-question-leftovers
pr: none
plan: blocked-question-leftovers
issue: 992
session: https://claude.ai/code/session_01J1YMK5Nq3jRHRskwKNofPY
agent: sonnet
updated: 2026-12-23
next: Retire, open the pull request, finish and merge
---

## Goal

Close the points `blocked-question-has-an-item` left open (issue 992), all but r54.

## Decisions

- A1: confirmed — topic run with the `[ -n "$sunasked" ] ||` guard deleted: before this change no case failed it (clerk's run); now `and not UNASKED as well` FAILS (`JOHARNESS_SELFTEST=always ./joharness.sh ci` on a mutant worktree, 2026-12-23).
- A2: confirmed — § Question's closing cases are all the manager's; orchestrator-reference.md § Release writes only `status: abandoned`.
- A3: confirmed — the typed-answer bullet writes `next:` and pushes, no `Orchestrator relays the ` subject.
- A4: confirmed — `question_recheck` refuses only the `product: human-review label on PR` text, so a block held by a freeze with `rests:` is still rechecked.
- orchestrated.md (outside `scope:`) gets one clause naming the § Question exception, else its "only a human removes it" contradicts the new rule.

- Research (r21 vs r22): a released-but-unclosed issue should leave the `label:human-review` filter, and an agent must never remove a label that may be a human's freeze. A label carries no author, so the two cannot both hold; the freeze wins (`orchestrated.md`). The label stays.

## Review

- r1: (verifier) the picked-up `question:` issue's "Else" bullet made the manager block on a moot question (fixed: r8 states what a moot but labelled question does)
- r2: (verifier) the recheck could take an older typed answer in `## Decisions` as the standing question's (fixed: only a line added after the last block commit)
- r3: (verifier) § Label at merge's `-G` search can hit a later copy whose parent `next:` is `Recheck:` (fixed: the hit whose parent holds the question)
- r4: (verifier) no needle pinned the `## Decisions` form the r66 search needs (fixed)
- r5: (verifier) absorbed-block and answered bullets never cleared `issue:` (fixed)
- r15: (verifier) pass over 18c79bc5..eec302fa: 5 findings (no change)
- r6: acceptance: the r52 case FAILS with the `[ -n "$sunasked" ] ||` guard deleted, and the new r53, r66, r68, r69 needles FAIL against the base's `manager-reference.md` (mutant worktree, `JOHARNESS_SELFTEST=always ./joharness.sh ci`, 2026-12-23) (no change)
- r16: (verifier) pass over eec302fa..bc2ffde9: 3 findings (no change)
- r7: (verifier) re-pass: the nudge bullet's "act on `next:`" let a still-blocked manager act on its own question (fixed: still blocked with no relay commit = exit)
- r8: (verifier) re-pass: the picked-up "Else" defined no `next:`/`rests:` for a successor, and a moot labelled question still blocks (fixed: both written; only a human's answer lifts the label outside the absorbed case)
- r9: (verifier) re-pass: r6's failure count was stale after r4 added a needle (fixed: count dropped)
- r10: /code-review: the pickup's "as Find or open does" could close the plan's own `issue:` (fixed: exact title only)
- r11: /code-review: a released but unclosed `question:` issue would be relabelled into a freeze (fixed: its own case)
- r12: /code-review: § Label at merge sent a freeze-typed answer to `next:` (fixed)
- r13: /code-review: `manager.md` §1 never ordered the search (fixed)
- r14: r54 (the `stalled:`/`respawns:` question post) is not built here (wontfix: plan's Issue remainder, asked on #992)

- r17: (verifier) pass over bc2ffde9..a2f7530f: 4 findings (no change)
- r18: (verifier) the released-but-unclosed case read any footed `answered:` line, a stranger's included (fixed: author with write access)
- r19: (verifier) no needle pinned the r7, r8 and r10-r13 fixes (fixed: seven needles)
- r20: (verifier) a moot question with no label was blocked on and labelled (fixed: record and close)
- r21: (verifier) "No label." left the label on a half-released issue (fixed: removed before close)

- r24: (verifier) pass over a2f7530f..37af4ced: 2 findings (no change)
- r22: (verifier) r21's fix removed a label that may be a human's freeze (fixed: never removed there)
- r23: (verifier) r19's needles left the "never label it" and label clauses unpinned (fixed)
- r28: (verifier) pass over 37af4ced..33455a41: 3 findings (no change)
- r25: (verifier) a labelled released `question:` issue left open can be hit again by Find or open and posted onto a freeze (wontfix: needs a half-release told from a freeze, filed #1008)
- r26: (verifier) nobody is told to remove that leftover label (wontfix: same cause, filed #1008)
- r27: (verifier) two clauses of the released-but-unclosed bullet have no needle (wontfix: another fix owes another pass, filed #1008)

## Blockers

None.
