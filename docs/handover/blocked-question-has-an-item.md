---
workstream: blocked-question-has-an-item
status: in-progress
branch: claude/blocked-question-has-an-item
pr: none
plan: blocked-question-has-an-item
issue: 895
session: https://claude.ai/code/session_01J1YMK45ZTHWWaxSGdEteQ8
agent: opus
updated: 2026-12-23
next: Verifier re-pass over the last fix commit, ci green, retire, PR
---

## Goal

A blocked manager with no open pull request and no plan `issue:` has no GitHub
item, so its question reaches no `human-review` inbox (issue 895). Every human
block gets one item a human can answer from a phone.

## Decisions

- A1: confirmed — `git grep -n "Neither item" .agents/docs/manager-reference.md`
  on fbf6d899: "an orchestrator turn only".
- A2: confirmed — readers of a workstream `issue:`: the format lint, `clerk`'s
  `claimed`, the session-start hook, and `dsf_fast_issue` (`plan: fast` only).
  `own_defect_park` reads the plan's.
- `asked:` marks where the question sits: `issue:` cannot, because a claimed
  `defect:` issue is one the clerk skips, and it says nothing about a comment
  that failed.
- `asked:` churned (r13, r16, r19, r25, r26): each fix named an event (resume,
  recheck, answer). Requirements: a block never re-posts, an unposted question
  is always flagged, no stale line hides a later block. The first and third
  conflict only when tied to events. So the rule states two facts, no event:
  `asked:` speaks of this commit's `next:`; the `question:` issue is open while
  a question of the manager's is open on it.
- An item under a freeze counts as existing: a second issue would not help,
  § Relay refuses any answer while a read item is frozen.
- The clerk skips on title plus claim or comment, not title alone: a person may
  title an ordinary issue `question:`. The push before the comment covers the gap.

## Blockers

none

## Review

- r1: (plan-checker) UNASKED read only the workstream `issue:`, a question on the plan's issue misflagged (fixed)
- r2: (plan-checker) UNASKED false on `waits on plans` and `drafted:` blocks (fixed)
- r3: (plan-checker) frozen plan issue: open a second item or not (fixed: not, said in the rule)
- r4: (plan-checker) `issue:` left naming a closed issue hides the next block (fixed: `issue: none`)
- r5: (plan-checker) "whoever asked: the clerk" contradicts the clerk skip (fixed: excepted, issue triggers too)
- r6: (plan-checker) clerk race between opening and commenting (fixed: push order)
- r7: (plan-checker) byte numbers and sibling plans stale (fixed)
- r8: (plan-checker) acceptance: no command for the needles, no failing result, edits uncovered (fixed)
- r9: (plan-checker) `issue:` absent or `none`, title author, pointer place, sender identity ambiguous (fixed)
- r10: (plan-checker) Goal does not cover the control-session bullets; manager.md repeat (fixed: Goal widened, detail in the reference)
- r11: (verifier) manager.md pointer without a period reds ci (fixed)
- r12: (verifier) refusal wording broke an existing needle (fixed: old line kept, the failed checks follow it)
- r13: (verifier) UNASKED false when the question sits on a filed `defect:` issue (fixed: `asked: <n>`)
- r14: (verifier) nothing pointed the orchestrator at the UNASKED rule (fixed: its row in orchestrator.md)
- r15: (verifier) UNASKED message unbounded when the post keeps failing (fixed: gated by `notified=`)
- r16: (verifier) issue opened, comment failed: flag silent (fixed: `asked: none` forces it)
- r17: (verifier) `waits on plans` matched anywhere in `next:` (fixed: anchored)
- r18: (verifier) pass over 07d316c6..9d721b50: 5 findings (no change)
- r19: (verifier) a recheck re-block drops `asked:` (fixed: deleted only once an answer is acted on)
- r20: (verifier) already-asked path left `asked: none` (fixed: the label step always ends in `asked: <n>`)
- r21: (verifier) `notified=` written first suppressed the only UNASKED message (fixed: "before this pass")
- r22: (verifier) `asked:` in neither plan nor Decisions (fixed)
- r23: (verifier) `ci` red once on `two rechecks past a shallow clone's cut`, never again in 16 runs of the topic, 12 of them on `origin/main` (wontfix: no reproduction, functions outside the diff; #970)
- r24: (verifier) pass over 9d721b50..e759a1e4: 5 findings (no change)
- r25: (verifier) a recheck re-block kept `asked: none`, question never posted (fixed: the Ask step runs first)
- r26: (verifier) going on without an answer left `asked:` and the issue behind (fixed: cleared once no question of yours is open)
- r27: (verifier) r18's form was unreadable to the gate, its count lacked r23 (fixed)
- r28: (verifier) needle pinned the wording behind r25 (fixed)
- r29: (verifier) pass over e759a1e4..9e10191c: 5 findings (no change)
- r30: (verifier) a second question inherited the first one's `asked: <n>` (fixed: the line speaks of this `next:` only)
- r31: (verifier) a second question sent to an unrelated `defect:` issue (fixed: its item chosen from the top)
- r32: (verifier) "the question is gone" closed a labelled question against Recheck (fixed: only with no `human-review`)
- r33: (verifier) release into `waits on plans` or abandoned left the issue open (fixed)
- r34: (verifier) the "another question" outcome had no needle (fixed)
