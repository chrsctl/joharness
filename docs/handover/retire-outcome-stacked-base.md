---
workstream: retire-outcome-stacked-base
status: in-progress
branch: claude/retire-outcome-stacked-base
pr: none
plan: retire-outcome-stacked-base
issue: 983
session: https://claude.ai/code/session_01J1YMK6rYCmVjTTxCNrnikQ
agent: sonnet
updated: 2026-12-23
next: Merge origin/main, verify, retire and open the pull request
---

## Goal

A stacked pull request's merge ref must not red `retire outcome` or `fast lane` (issue 983).

## Decisions

- A1: confirmed — cases 29 and the fast-lane stacked case fail on origin/main's joharness.sh.
- A2: confirmed by GitHub's documented variable, unobserved here — `.github/workflows/ci.yml` sets `fetch-depth: 0`.
- The plan's base choice alone reds a stacked head that merged main: main's commits and files are excluded too (`lint_stacked_main`, `lint_merged_tree`, `lint_from_main`), only when the chosen base is not main.
- Review churn (r5 to r8 rework r1 to r3's fix): requirements are main's merged content not charged, own work charged (cherry-picks, conflict resolutions), stable when main moves, clean two-sided merges not charged. Comparing content with main cannot tell merged from copied; only history can, so the comparison is against an automatic merge of the base and every merged main commit.
- Research step (r11 to r13): the conflicting pair is "matching the automatic merge is not charged" against "a resolved conflict is charged" (modify/delete keeping main's file is both). One rule per case: a conflicted path is always charged. Done in place at this session's tier: a session cannot switch its model.

## Review

- r1: (verifier) stacked head that merged main reds on main's repaired deletes (fixed)
- r2: (verifier) same head: fast lane counts main's files (fixed)
- r3: (verifier) a promotion of main into another base answers for all of main (fixed)
- r4: (verifier) workstream file not updated in the code commit (fixed)
- r5: /code-review and (verifier): a cherry-pick of main was excluded, core paths included (fixed)
- r6: /code-review and (verifier): exclusion broke once main moved on (fixed)
- r7: /code-review: a clean merge of a file both sides edited was charged to the head (fixed)
- r8: (verifier) no case covered main in the fast lane's `--find-object` (fixed: case added; it passes on the previous commit too)
- r9: /code-review: `plans on this branch` and `review_report` still measure against main on a stacked merge ref (wontfix: the plan names two checks, #1000)
- r10: /code-review: a local run on a stacked branch measures against main (wontfix: the plan covers the merge ref, #1000)
- r11: (verifier) the stack's lower branch landing on main made two merge bases and main's files counted again (fixed)
- r12: (verifier) a git with no `merge-tree --write-tree` charged main's files silently (fixed: it says so)
- r13: (verifier) a modify/delete conflict resolved to main's file went uncharged, core path included (fixed)
- r14: (verifier) the no-automatic-merge message had no test (fixed: case 39)
- r15: (verifier) the fast lane printed that message twice (fixed)
- r16: (verifier) the message named one cause for two (fixed: says what is missing)
- r17: (verifier) a code file with a name git quotes was skipped as main's (fixed: case 40)
- r18: (verifier) nothing tested that the message prints once (fixed: case 39 counts it)
- r19: (verifier) the `no-op but the branch changes` line prints the path raw (wontfix: cosmetic, a red stays red, #1000)
- r20: (verifier) plan deletes are read without `-z`, pre-existing (wontfix: outside the item, #1000)
- r21: (verifier) pass over 21ef7363..fd28f7b2: 4 findings (no change)
- r22: (verifier) pass over fd28f7b2..d249909d: 4 findings (no change)
- r23: (verifier) pass over d249909d..51f4e955: 3 findings (no change)
- r24: (verifier) pass over 51f4e955..7707bffa: 3 findings (no change)
- r25: (verifier) pass over 7707bffa..a885d915: 3 findings (no change)
- r26: (verifier) pass over a885d915..630020c6: 2 findings (no change)

## Blockers

None.
