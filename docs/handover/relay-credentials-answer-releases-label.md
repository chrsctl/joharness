---
workstream: relay-credentials-answer-releases-label
status: in-progress
branch: manage/relay-credentials-answer-releases-label
pr: none
plan: relay-credentials-answer-releases-label
issue: none
session: https://claude.ai/code/session_01J1YMK3PA5u1oe14Fttxkzp
agent: opus
updated: 2026-12-21
next: Verifier re-pass over the fix commit, then retire and open the PR
---

## Goal

Settle the research file: does a human answer typed in the orchestrator's turn, carried only in `next:`, release `human-review`, and is Relay's write-push-nudge order enforced or only stated? Graduate the answer into `.agents/docs/manager-reference.md`.

## Decisions

- Answer: OPEN. § Question releases on an answer in `next:`; § Label at merge sent the reader to `orchestrated.md` § A human's answer, which reads GitHub alone. Fixed in § Label at merge.
- Trace = the relay commit, not `next:`: the retire commit deletes the file at exactly this step. Checked on four relays in canonical's history (f81fb7f5, a8fcb1d8, 368a16e8, e7513a85): each one's parent has the question as `next:`; the answer is in the commit, not always whole in `next:` (two point into `## Decisions`, one is an instruction).
- Churn research (r3 vs r8 vs r14): a relay must answer THIS ask; a block may have no comment to date it by. One rule holds both: each ask is a block commit, so a relay counts only with no later block on the same question. No clocks, no comments.
- Order stays advisory: `guard record` (`joharness.sh:cmd_guard`) checks the head before the push, never the push; the nudge is a control-plane message. The manager-side rule (nudge without commit = no answer) covers the wrong order.
- The freeze rule is unchanged: a relayed yes never lifts a freeze.
- `orchestrated.md` and selftest needles are outside a research diff (`research.md`, "What a research file is not"): plan `relayed-answer-release-text`.

## Rejected

- The orchestrator posting the answer on GitHub: its command bars it from GitHub comments; the manager's `answered: relayed:` line leaves the trace.
- A selftest asserting push before nudge: it could only pin the wording, no script sees the nudge.

## Review

- r1: (verifier) the merge-time block's `next:` was the label sentence, so a relay never matched the own question (fixed: own question word for word; label sentence for a freeze only)
- r2: (verifier) the answer is not always in the relay's `next:`; the record overclaimed (fixed: read the whole commit; record corrected)
- r3: (verifier) a relay older than a re-asked question could release it (fixed: must be committed after the newest question)
- r4: (verifier) no release form for a delegated or control-session answer (fixed: `<who>` in the form)
- r5: (verifier) "only trace on GitHub" false, the commit is there too (fixed: reworded)
- r6: (verifier) `guard record` checks the head before the push, not the push (fixed: reworded)
- r7: (verifier) wrong order is a delay, not harmless (fixed: reworded)
- r12: (verifier) pass over 3291a2f6..2045675d: 4 findings (no change)
- r8: (verifier) re-pass over 3291a2f6..2045675d: a relay for a block that posted no comment never qualified (fixed: the parent's `next:` alone decides)
- r9: (verifier) "no label on GitHub" false, `human-review` is there (fixed: `approved` named)
- r10: (verifier) `## Decisions` still said guard covers the push (fixed)
- r11: (verifier) unwrapped lines run two cases together (fixed: split, re-wrapped)
- r13: (verifier) pass over 2045675d..76576462: 3 findings (no change)
- r14: (verifier) with no comment posted a spent relay answers a re-asked question; r8's fix undid r3's (fixed: a later block on the same question spends the relay)
- r15: (verifier) freeze tested after the relay lookup (fixed: tested first)
- r16: (verifier) why-sentence covers only the in-turn half (fixed)
- r17: (verifier) pass over 76576462..f277c5b8: 2 findings (no change)
- r18: (verifier) same words re-asked, then death between the comment and its block commit: the spent relay reads as live (wontfix: needs a same-words re-ask and a death inside one push window; a comment-time test reopens r8)
- r19: (verifier) one short source line in the why paragraph (wontfix: renders the same)

## Blockers

None.

## Where to look

- `.agents/docs/manager-reference.md` § Question, § Label at merge
- `.agents/docs/orchestrator-reference.md` § Relay
- `.agents/docs/orchestrated.md`, A human's answer
