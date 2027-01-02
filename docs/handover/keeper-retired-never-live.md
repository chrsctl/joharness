---
workstream: keeper-retired-never-live
status: done
branch: claude/keeper-retired-never-live
pr: none
plan: fast
issue: 1094
session: https://claude.ai/code/session_01J1YMK3yudeDtzpALUsusW1
agent: haiku
updated: 2027-01-02
next: Run ci and the haiku verifier, record the review, retire and open the pull request
---

## Goal

REROOT hands a retired orchestrator's fleet to the keeper. The keeper read the fallback wake REROOT leaves as proof of life and started no successor (issue 1094).

## Decisions

- The rule goes in `keeper.md` step 2, not only in the reference: the keeper reads that one file on a wake.

## Review

- r1: (verifier) "asked you for a successor" is false when the doorbell is refused (fixed: clause gone)
- r2: (verifier) the wake is called REROOT's fallback for the duplicate title too, which REROOT never sets (fixed: names the retired session only, "may hold")
- r3: (verifier) a pending wake under a third title stays open to the same misreading (fixed: the rule covers any other title)
- r4: (verifier) the wake clause is in keeper.md only, not in the reference's LIVE definition (wontfix: that definition already excludes the title, and the keeper acts on step 2)
- r5: (verifier) "§ REROOT" names no file (fixed)
- r6: (verifier) the test pins text, not how a keeper reads it (wontfix: same shape as every keeper rule's pin)
- r7: (verifier) re-pass over the reworded rule and its pin: clean (no change)
- r8: edge pass over the whole diff by its author: clean (no change)
- r9: the sentence's place broke the line the failed-spawn order check anchors on, red in `finish` (fixed: moved right before the LIVE verdict, title spelled out)

## Blockers

None.

## Where to look

- `.claude/commands/keeper.md` step 2 — the LIVE definition the keeper applies.
