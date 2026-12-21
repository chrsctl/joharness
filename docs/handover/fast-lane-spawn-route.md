---
workstream: fast-lane-spawn-route
status: in-progress
branch: claude/research-fast-lane-spawn-route
pr: none
plan: fast-lane-spawn-route
issue: none
session: https://claude.ai/code/session_01J1YMK7UA64MvRSny7Ck4cf
agent: sonnet
updated: 2026-12-21
next: Retire, open the pull request, merge
---

## Goal

Settle research `fast-lane-spawn-route`: which role a session spawned for a human-ordered `plan: fast` fix takes.

## Decisions

- Answer: no role takes a fast-lane spawn (research finding, grep of manager.md for `fast` empty). Report stands. Graduated as a non-role spawn block in orchestrator-reference.md § Role sessions (the finding's option 1).
- Option 2 (a Loop step 2 line) not added: the orchestrator's Never list already bars fixing code in its own session. Reaching the block from that line is plan fast-lane-order-pointer (r5). Option 3 is core path, not needed.
- No slot, no dispatch row: `dispatch` rows come from queue claims, and `dispatch_retired_edges` yields no item for `plan: fast`.

## Rejected

None.

## Review

- r1: (verifier) spawn prompt to the verifier carried a sentence beyond tier, branch, merge base, stem (wontfix: process only, the report says it judged the diff without it; the re-pass prompt carries none)
- r2: (verifier) fallback to a plan-only pull request leaves the fast claim standing, issue reads claimed for good (fixed: delete the workstream file and push)
- r3: (verifier) Out-of-band arm would ledger a spawn dispatch never shows (fixed: no ledger entry, that arm included)
- r4: (verifier) child never told to write issue: (fixed: in the prompt)
- r5: (verifier) orchestrator.md Never line can answer "none" without reaching the block (wontfix: outside this item's graduation target, plan fast-lane-order-pointer)
- r6: (verifier) duplicate guard named no reading (fixed: clerk claimed line or open pull request)
- r7: (verifier) second no-checkout spawn undefined for a non-role (fixed)
- r8: (verifier) why not graduated (fixed: why-sentence in the block)
- r9: (verifier) pass over 1863555b..88578a4c: 8 findings (no change)
- r10: (verifier) re-pass prompt named the fix commit (wontfix: process only, the report judged the whole diff)
- r11: (verifier) duplicate guard could read stale refs or a clerk with no claimed line (fixed: fetch first, no line = no spawn)
- r12: (verifier) plan A1 evidence command matched fast-forward (fixed)
- r13: (verifier) fallback plan did not record the issue number (fixed: in the prompt)
- r14: (verifier) Decisions claimed the pointer reaches the block, against r5 (fixed)
- r15: (verifier) pass over 1863555b..ec6155f7: 5 findings beyond the prompt one (no change)
- r16: (verifier) pass over ec6155f7..9bb0f7a2: 4 findings beyond the base one (no change)
- r17: (verifier) flags the given base as not the merge base (wontfix: agent-selection.md sets a re-pass base to the parent of the earliest fix commit)
- r18: (verifier) guard ignored planned, a manager and a fast session could take one issue (fixed)
- r19: (verifier) an UNREADABLE claimed line passed the guard (fixed)
- r20: (verifier) r15 count reads one high (no change: five findings, r11 carries two)
- r21: (verifier) fallback plan had no value for an order with no number (fixed: as the claim line)
- r22: (verifier) pass over 9bb0f7a2..9d2a0db6: 0 findings on the diff (no change)
- r23: (verifier) a repeat order before the first fast session pushes can spawn twice (wontfix: the human's own repeat, in a window the report's session id shows)

## Blockers

None.

## Where to look

- `.agents/docs/orchestrator-reference.md` § Role sessions — graduation target.
