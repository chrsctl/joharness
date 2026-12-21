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
next: Verify, record review, run ci and verify, retire, open the pull request
---

## Goal

Settle research `fast-lane-spawn-route`: which role a session spawned for a human-ordered `plan: fast` fix takes.

## Decisions

- Answer: no role takes a fast-lane spawn (research finding, grep of manager.md for `fast` empty). Report stands. Graduated as a non-role spawn block in orchestrator-reference.md § Role sessions (the finding's option 1).
- Option 2 (a Loop step 2 line) not added: the orchestrator's Never list already bars fixing code in its own session, and its `the human's order` pointer reaches the new block. Option 3 is core path, not needed.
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

## Blockers

None.

## Where to look

- `.agents/docs/orchestrator-reference.md` § Role sessions — graduation target.
