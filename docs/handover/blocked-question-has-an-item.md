---
workstream: blocked-question-has-an-item
status: in-progress
branch: claude/blocked-question-has-an-item
pr: none
plan: blocked-question-has-an-item
issue: 895
session: https://claude.ai/code/session_01J1YMK4fLws4sZpPYzx2TGc
agent: opus
updated: 2026-12-23
next: Review done. Retire this file and the plan, open the pull request, finish, merge.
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
- Research step (review churn over r13, r16, r19, r25, r26, r30, r32; effort
  raised in place). Requirements: R1 a posted question is never flagged, R2 an
  unposted one always is, across a recheck too, R3 a new question starts
  unasked, R4 the question issue closes once nothing is open on it, R5 a
  labelled unanswered question is never closed as done. The pair in conflict:
  R1/R2 need the state to outlive a recheck, R3 needs it to die with its
  question, and a field of its own (`asked:`) dies with neither. Resolved: the
  state is a mark at the end of `next:`, `[asked <n>]`, so it is copied with the
  question and gone with it. `asked:` is dropped.
- Research step again (orchestrator's order, 159ab0c3 merged with dc494fe4):
  the text holds R1 to R5 and the pair stays resolved by the mark. A2 holds
  too: nothing merged since adds a reader of a workstream `issue:` or `next:`.
  Recorded as `Churn-research:` trailers, which no earlier commit carried.
- An item under a freeze counts as existing: a second issue would not help,
  § Relay refuses any answer while a read item is frozen.
- The clerk skips on title plus claim or comment, not title alone: a person may
  title an ordinary issue `question:`. The push before the comment covers the gap.

## Blockers

Looped, killed by the orchestrator 2026-12-23: 16 commits since main,
.agents/docs/manager-reference.md rewritten 10 times, `next:` unchanged since
2026-12-23T07:41Z. Commits:

```
159ab0c3 UNASKED: read an unmarked pull request, never ask on it twice
58b08326 UNASKED: never on a freeze; the message names the missing mark
fe4e0a14 Merge origin/main
6181ce05 Say where a failed draft's question gets its mark
1dfe439a orchestrator.md: under its byte bound
3785b74e Mark a question on an undrafted pull request; restore a pinned sentence
c91c6cc7 orchestrator.md: trim under its byte bound
29a21832 Merge origin/main
0e4449ca The asked state is a mark in next:, not a field of its own
838c95b4 asked: speaks of this commit's question only; when a question issue closes
9e10191c Merge origin/main
b46f2fc0 asked: true at every commit, by what the manager does next
e759a1e4 asked: outlives a recheck; UNASKED message judged before the push
9d721b50 UNASKED: read asked:, bound the message, point at the rule
07d316c6 A human's block with no GitHub item opens a question issue
fbf6d899 Claim blocked-question-has-an-item
```

Respawned 2 times already (the run's limit), so no successor was started. A
successor does the research step FIRST (agent-selection.md, review churn): list
every requirement .agents/docs/manager-reference.md must satisfy, find the
conflicting pair, resolve it, THEN fix once. All work was pushed at 159ab0c3.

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
- r35: (verifier) pass over 9e10191c..838c95b4: 3 findings (no change)
- r36: (verifier) a recheck's first commit deleted `asked:`, r16 and r13 again (fixed: field replaced by the `[asked <n>]` mark in `next:`)
- r37: (verifier) r32 and r33 had no needle (fixed: one per closing case)
- r38: (verifier) abandoned with an open question: its issue stayed open, unowned (fixed: closed `not_planned` with a comment)
- r39: (verifier) pass over 838c95b4..c91c6cc7: 4 findings (no change)
- r40: (verifier) byte trim cut a pinned sentence, ci red (fixed: restored, trimmed elsewhere)
- r41: (verifier) question on a pull request whose draft failed reads UNASKED (fixed: marked too)
- r42: (verifier) orchestrator could read the mark as a new question and push twice (fixed)
- r43: (verifier) `not_planned`, the closing guard and the no-`#` rule had no needle (fixed)
- r44: (verifier) pass over c91c6cc7..1dfe439a: 2 findings (no change)
- r45: (verifier) the failed-draft mark stood in a list that manager skips (fixed: moved to § Block on an open pull request)
- r46: (verifier) mark before the failure note is not read (fixed: "last of all")
- r47: (verifier) pass over 1dfe439a..fe4e0a14: 2 findings (no change)
- r48: (verifier) a freeze with a failed draft read UNASKED for good (fixed: excluded, as question_recheck does)
- r49: (verifier) the UNASKED message did not lead a pull request's manager to the mark (fixed)
- r50: (verifier) pass over dc494fe4..e5cf0fad: 6 findings (no change)
- r51: (verifier) three needles pinned wording 159ab0c3 replaced, ci red (fixed)
- r52: (verifier) the STARVED "one flag, not both" case passes without its guard (wontfix: ordered to a leftover; #992)
- r53: (verifier) RELEASE leaves a question issue open and unowned (wontfix: ordered to a leftover; #992)
- r54: (verifier) `stalled:` and `respawns:` blocks get no GitHub item (wontfix: out of the plan's Scope; #992)
- r55: (verifier) an answer the human typed in the manager's own session read as refused (fixed)
- r56: (verifier) an `INVALID BLOCK?` message fell through the closed list to "stay blocked" (fixed)
- r57: (verifier) byte numbers in the plan's Traps are stale (no change: the plan retires here)
- r58: (verifier) pass over e5cf0fad..8a782e0e: 4 findings (no change)
- r59: (verifier) `Churn-research:` lines stood outside the trailer block, churn red (fixed: one block, on this commit)
- r60: (verifier) a typed answer under a freeze replaced the question in `next:`, an invalid block (fixed)
- r61: (verifier) a typed credential was ordered into a pushed file (fixed)
- r62: (verifier) `INVALID BLOCK?` "do the work" left `status: blocked` (fixed)
- r63: (verifier) pass over 8a782e0e..a21d25e5: 3 findings (no change)
- r64: (verifier) an answer typed under a freeze is stored where nothing reads it, the human not told (fixed)
- r65: (verifier) a resume nudge fits no line of the message list (fixed)
- r66: (verifier) § Label at merge does not find an answer typed to the manager, may ask twice (wontfix: ordered to a leftover; #992)
- r67: (verifier) pass over a21d25e5..43303a48: 3 findings, all low (no change)
- r68: (verifier) a resumed manager reads "act on the relay", its `next:` holds no relay (wontfix: the nudge itself says continue; #992)
- r69: (verifier) "nothing resumes you" is untrue when a recheck fires under a freeze (wontfix: costs one wake; #992)
- r70: (verifier) this file's `next:` was stale (fixed)
