---
workstream: audit-c2-own-defect
status: in-progress
branch: claude/audit-c2-own-defect
pr: none
plan: audit-c2-own-defect
issue: 966
session: https://claude.ai/code/session_01J1YMK3TKs6nEvpG1xxW4Qg
agent: sonnet
updated: 2026-12-23
next: retire, PR, finish, merge
---

## Goal

Audit check C2 must not call a sound test a `CONCERN` when the case guards a
defect the same branch added and then fixed (issue #966, plan
`audit-c2-own-defect`).

## Decisions

- A1: confirmed — `c2-run.sh` prints `code from:` = P and builds `nofix` from it.
- A2: confirmed — `c2-run.sh retire-outcome-trailer-paragraph` (2026-12-23): both case 11 rows `PASS PASS new`, FLIP 2; ledger row says CONCERN.
- A3: confirmed — `wc -c` 7172, bound 6668 + tenth = 7334.
- Search also runs at `${retire}^` and must count there: a mistyped text reads 0 everywhere and would exempt anything. Tightens the plan's wording, loosens nothing.

## Review

- r1: (verifier) searching the wrong text fails when the fix removes it, so the sound case stays CONCERN (fixed: search what the branch added that held the defect and outlived the fix)
- r2: (verifier) with several pairs `code from:` is not the without tree, c2-run.sh reverse-applies earlier pairs on it (fixed: exempt at pairs 1 only)
- r3: (verifier) a wrong or renamed path reads as a false lack, loosening C2 (fixed: whole tree but docs, no path to mistype)
- r4: (verifier) git grep without -F reads the text as a regex (fixed: -F)
- r5: (verifier) several exempt cases with NO FLIP not covered by the singular (fixed: every new case exempt)
- r6: (verifier) orchestrated.md Roles row says audit never opens product code (no change: a count prints no code, nothing is opened; the command states the exception)
- r7: (verifier) "every new case exempt" is vacuously true with no new case, so NO FLIP could read N/A (fixed: needs new cases, all exempt)
- r8: (verifier) a string only the new test holds passes the search, so a lack is shown with no product code (fixed: selftest paths excluded)
- r9: (verifier) pass over f68a8e45..8bb8773e: 6 findings (no change)
- r10: (verifier) pass over 8bb8773e..a20060ac: 2 findings (no change)
- r11: (verifier) no permitted source for the search text, row words alone miss and case 11 stays CONCERN (fixed: text from the row or a case label)
- r12: (verifier) the search shows the string is new, not the defect, so a reviewer can pick an unrelated message (wontfix: the plan leaves "lack shown" to the reviewer; text is now tied to row or label and the note cites the row)
- r13: (verifier) "asserts what the Goal names" could be read to keep case 11 a CONCERN (no change: the plan's own words; case 11 limits the naming, is not the naming)
- r14: (verifier) .agents/docs prose counts as a lack shown with no product code (fixed: every docs/ directory excluded)
- r15: (verifier) pass over a20060ac..6ea1234b: 4 findings (no change)
- r16: (verifier) rule reaches FINE only when the reviewer picks words that match, row words alone miss (no change: the rule names row and case labels as the source, case 9's label reaches it; a miss keeps today's CONCERN)
- r17: (verifier) pass over 6ea1234b..7241aeb4: 1 findings (no change)
- r18: a search text starting with a dash is read as an option (fixed: -e)
- r19: row text pasted into a quoted argument can break or run the command (fixed: quote-free text)
- r20: the new description line is not valid YAML, a colon inside an unquoted value (fixed: semicolon)
- r21: a Goal with no case of its own can read N/A when the only new case is exempt (wontfix: the plan's scope line states this verdict; a PASS/PASS case for what the Goal names is still CONCERN)
- r22: row words and doc-only defects can miss the search, and the Roles table names no count exception (no change: a miss keeps today's CONCERN; r6, r16)

## Blockers

None.

## Where to look

- `.claude/commands/retro-audit.md` — §3, C2, and the read fence at the top.
- `.agents/scripts/c2-run.sh` — `code from:`, the `nofix` tree.
