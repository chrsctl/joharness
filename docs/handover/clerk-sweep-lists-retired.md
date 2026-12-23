---
workstream: clerk-sweep-lists-retired
status: in-progress
branch: claude/clerk-sweep-lists-retired
pr: none
plan: clerk-sweep-lists-retired
issue: 934
session: https://claude.ai/code/session_01J1YMK61SiG17B6VhzLaz7R
agent: sonnet
updated: 2026-12-23
next: retire commit, PR, merge
---

## Goal

Plan `docs/plans/clerk-sweep-lists-retired.md` (issue 934): the clerk sweep
lists every retired-plan issue no live plan names, without closing unfinished work.

## Decisions

- A1: confirmed — `clerk_sweep` called `clerk_issue_nums docs/plans all`.
- A2: confirmed — the new sweep adds #535 #687 #729 #825 #837 #872 #874 #876.
- A3: confirmed — 354 paths plain, 437 with `--full-history`, 2026-12-23.
- Past the plan's "only ADDED plan files": a number an unmerged branch ADDS to
  an existing plan also hides it (clerk.md §3 folds duplicates that way; else
  the sweep closes planned work). Inherited numbers still hide nothing.
- A plan deleted unbuilt is a closing rule in the doc, not code: a built plan
  added and deleted in one branch looks the same in git.
- Retiring merge: `log --first-parent --ancestry-path` printed nothing for a
  side-branch commit (git 2.43), so rows named the deleting commit. Fixed here.
- Duplicate deletion = same stem and blob whose merge found no file to delete.

- Consumer check: fresh consumer bootstrapped from 38f1cd4b, `clerk sweep`
  exit 0, `ci: pass`, 2026-12-23.

## Review

- r1: unbuilt, withdrawn plan reads as retired and nothing stops the close (fixed: doc rule)
- r2: number added to a queued plan on an unmerged branch hid nothing (fixed: AM diff, new numbers only)
- r3: retire, revert, retire kept the old merge (fixed: ancestor = counted again)
- r4: orphan branch with TEMPLATE.md made the listing `?`, unnamed (fixed: filtered, named on stderr)
- r5: workstream `next:` stale beside the code (fixed)
- r6: one `list_issues` read is one page; "those lines" had no antecedent (fixed)
- r7: (verifier) spawn prompt carried more than subagents.md allows (no change: re-pass prompt is bare)
- r8: (verifier) same as r2, reproduced (fixed: with r2)
- r9: (verifier) same as r1, reproduced (fixed: with r1)
- r10: (verifier) same as r3, two ways (fixed: with r3)
- r11: (verifier) `?` paths and a modified plan untested (fixed: orphan and fold cases)
- r12: rows named the deleting commit as the retiring merge (fixed: rev-list against first-parent merges)
- r13: (verifier) direct-commit deletion credited to a branch cut after it (fixed: merge must not hold it in ^1)
- r14: (verifier) vetoed twin dated the row (fixed: a deletion counts when its merge found the file)
- r15: (verifier) r12's test passed without the fix (fixed: the branch takes main in before it merges; FAILs on 9ba46d56's script)
- r16: (verifier) inherited-number and re-planned-stem guards untested (fixed: cases 913, 915)
- r17: (verifier) superseded plan kept a finished issue open for good (fixed: unless another plan in the row carried it)
- r18: (verifier) orphan branch with only INDEX.md made the listing `?` (fixed)
- r19: abandoned branch that added a plan still hides its issue, plan Out of scope (wontfix: #961)

## Blockers

None.

## Where to look

- `joharness.sh:clerk_sweep`
