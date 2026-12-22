---
workstream: dispatch-row-reads-own-claim
status: in-progress
branch: claude/dispatch-row-reads-own-claim
pr: none
plan: docs/plans/dispatch-row-reads-own-claim.md
issue: 917
session: https://claude.ai/code/session_01J1YMK54oqJGB6Um5c1GEUe
agent: sonnet
updated: 2026-12-22
next: Retire, open the pull request, finish, merge
---

## Goal

One branch can carry two workstream files; each dispatch row must read the
file that claims its own item (issue 917).

## Decisions

- A1: confirmed — the row's `ws=` ended in `head -1`, whatever `$path` was.
- A2: confirmed — `queue-context.sh` claims= block reads `plan:` for every item kind.
- A3: confirmed — the new fixture (one branch, two claims, both orders) is red without the fix: `.agents/harness/selftest.sh` on a clone with the new cases and
  `joharness.sh` at 7e5a491f, 2026-12-22: 4 failed, the two row and two count assertions.
- A4: confirmed — `handover-context.sh:rank_of`: live ranks 2/3, blocked 4, abandoned 5.
- Helper `claim_file_of` reads files only when the branch lists two or more.
- Other one-file picks read, none picks for a given item: `cmd_upgrade` (any claim, message only),
  `release_human` fallback and `dispatch_retired_edges` `swept` (the branch's retired record; item
  derived from it), the `-S` search in the verifier re-pass line (a commit, not a file).

## Review

- r1: (verifier) no case for "prefer a claim not abandoned", nor for "no file claims = first listed" (wontfix: the hook lists abandoned after every live and blocked file, so the preference cannot be observed through dispatch; first-listed is the old behaviour)
- r2: (verifier) A3 pointed at an empty Review and no PR, no command or time named (fixed)
- r3: live-row assertions passed with the fix reverted; folded into one per order (fixed)
- r4: (verifier) pass over dd9aa968..392cc7f1: 2 findings (no change)
- r5: (verifier) failure output piped into `indent`, which reads $1: rows never printed; all 9 such lines in dispatch-park.sh (fixed)
- r6: (verifier) A3 named assertions r3 had folded away (fixed)
- r7: (verifier) pass over c5f3f83d..d9ab3c87: 0 findings (no change)

## Blockers

None.

## Where to look

- `joharness.sh:cmd_dispatch` — `ws=` pick in the in-flight row loop.
