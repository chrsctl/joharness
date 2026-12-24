---
workstream: repass-after-main-merge
status: in-progress
branch: claude/repass-after-main-merge
pr: none
plan: repass-after-main-merge
issue: 1031
session: https://claude.ai/code/session_01J1YMK7KDaCZJP6RTJzR34S
agent: opus
updated: 2026-12-24
next: retire, pull request, finish, merge
---

## Goal

An owed verifier re-pass must not disappear because the branch merged a `main`
that changed something under `docs/handover/` (issue 1031).

## Decisions

- A1: confirmed — the new A1 case fails on origin/main d8509ae0.
- A2: confirmed — same walks, first parents only, find the file and the commit.
- A3: confirmed for the false debt, the lost debt and the wrong merge base: that
  patch fails rmm-clean, rmm-owes and rmm-late.
- One FILE is the branch's own: one its first-parent line added or edited, never
  one it only deleted. No such file = any the range wrote, so a taken-over debt
  survives a merge of main too.
- Its last VERSION is carried from parent to child over the whole range
  (`fb_last_write`): written here, or a parent's, or kept once the file is gone.
  At a merge where the file is gone and the sides disagree: the side whose
  version is not the merge base's, as git merges. Whole versions, never lines.
  main's version is ignored.
- Limit, accepted by the human (option 1): several merge bases that disagree. git
  merges them into one first, this does not: a side equal to any of them has not
  moved, so the wrong side can be read, a debt missed or one not owed.
- Limit: a conflict nobody settled (both moved, then retired apart) = the first
  parent's; a `-s ours` over a record already retired leaves no trace to read.
- Every `fb_workstream` caller changes. Findings read over all 874 merges of
  d8509ae0 (scratch loop over `fb_workstream | fb_findings`, 2026-12-24): 6623
  before, 6687 now; no edge reads fewer than before.
- Churn research: every rule that stood in for the three-way merge (first
  parents, commit date, the retire, one write descending from the other, which
  side had seen which) agreed with it on most histories and lost a debt on the
  rest. So the rule is now that merge's own, on whole versions.

- Answered here by the human, 2026-12-24: option 1, back to b6a85545's rule with
  the limit written down, one more review pass, merge if review and checks are
  clean, churn ceiling lifted for this branch only (`JOHARNESS_CHURN_LIMIT=0`).
- Answered here by the human, 2026-12-24: merge with r67 filed as #1071, once local
  `finish` passes with the churn ceiling lifted, GitHub red on churn alone or not.
- The three new cases (rmm-inherited, rmm-crossreuse, rmm-three) fail with
  0d5137cf's rule and pass with this one (review topic alone, 2026-12-24).
- The human answered the block in control session
  session_01J1YMK42WeUQJnMpc5SAkXa (question dialog, read there): option 1, one
  more re-pass and the churn ceiling lifted for this branch only
  (`JOHARNESS_CHURN_LIMIT=0` in the environment, never the conf), merge if both
  are clean.

## Rejected

- `--full-history ^origin/main` on every base: reads records of merged side
  branches (plan A3).
- First parents for the content and the `-S` walk too: a pull brings the fix or
  the retire on the second parent, so the merge base came out after the fix and
  the content stale (r8, r9).
- The newest edit by commit date (r22), the tree before the newest ordinary retire
  (r28, r29), the retired version written or merged last (r34, r35), the write no
  other descends from (r39, r40), the side that had seen the other's version
  (r45, r49): each loses a debt to a stale clone or to main.

## Review

- r1: (plan-checker) no case catches a merge base too old: a side branch's earlier `r7` (fixed: rmm-late case, plan Acceptance)
- r2: (plan-checker) the plan does not say where `aside.md` is retired, and the answer changes which fixes pass (fixed: plan Acceptance, both shapes covered)
- r3: (plan-checker) the plan does not say whether the other `fb_workstream` callers change (fixed: plan A4, all of them)
- r4: (plan-checker) "the branch's own" commits undefined (fixed: plan A4, first parents)
- r5: (plan-checker) A1 with `TEMPLATE.md` misses a fix that reads main's records (fixed: main now brings a fixed finding in `amain.md`)
- r6: (plan-checker) only one Acceptance item says what fails (wontfix: measured on the old code and the A3 patch, see Decisions)
- r7: (plan-checker) queued `show-infile-text` edits `review_repass_owed` too (no change: both `shared:`)
- r8: correctness pass: a fix pulled in by a merge gave a merge base AFTER the fix (fixed: rmm-pullfix case)
- r9: correctness pass: a pull that brings the retire read the stale version, debt lost or false (fixed: rmm-pull case)
- r10: correctness pass: a main or side record the branch only deletes was read as its own (fixed: "retire all three" case)
- r11: correctness pass: stacked, main reusing the file name lost the debt (fixed: rmm-name case)
- r12: correctness pass: a taken-over debt lost after a merge of main (fixed: rmm-takeover case)
- r13: correctness pass: an old record left open beside the branch's new one owes nothing (wontfix: intended; it has the shape of a merged side record, which the plan requires to owe nothing)
- r14: security pass: no new issue; a finding id prints raw, escapes included (no change: pre-existing, plan show-infile-text)
- r15: (verifier) pass over d8509ae0..7dd16174: 5 findings (no change)
- r16: (verifier) a pull that brings a new fix and the retire loses the debt (fixed: `fb_workstream_at`, same as r9)
- r17: (verifier) a pull that brings the pass and the retire leaves a false debt (fixed: rmm-pull case, same as r9)
- r18: (verifier) the merge base is the pull merge, after the fix (fixed: rmm-pullfix case, same as r8)
- r19: (verifier) plan text "in every case main brings a record" is false for the pull case (fixed)
- r20: (verifier) a comment misstates when the second walk runs (fixed: comment rewritten with the code)
- r21: (verifier) pass over 7dd16174..3f75d848: 4 findings (no change)
- r22: (verifier) a clean merge of two edits to the record reads one side only, debt lost or false (fixed: rmm-bothfix and rmm-bothpass cases)
- r23: (verifier) a record written in a merge commit reads stale on real edges 43800ae4 and 82593973 (fixed: tree read, 3 and 34 fixed findings read again)
- r24: (verifier) r16 to r20 were recorded after their fix commit, so the printed merge base hid the fix (no change: the pass got 7dd16174 by hand; later findings land with their fix)
- r25: (verifier) the A3 count of failing cases was stale (fixed: cases named instead)
- r26: (verifier) a renamed record, or another record edited, is read in place of the own one (wontfix: pre-existing, filed #1046)
- r27: (verifier) pass over 3f75d848..67ab2451: 5 findings (no change)
- r28: (verifier) a retire made in a merge commit loses the debt, three real edges too (fixed: rmm-mretire case, 874 edges compared)
- r29: (verifier) both sides of a pull retire, the stale one last: debt lost or false (fixed: rmm-twicefix and rmm-twicepass cases)
- r30: (verifier) the new cases retire in an ordinary commit on one side only (fixed: the r28 and r29 cases)
- r31: (verifier) "rest equal" held inside the 150-edge window only (fixed: all 874 edges measured)
- r32: (verifier) plan A3 says the too-old merge base was not reproduced, it was (fixed: plan A3)
- r33: (verifier) pass over 67ab2451..f5ec3aa1: 3 findings (no change)
- r34: (verifier) a stale side's merge counts as a write, debt lost or false (fixed: rmm-carryfix and rmm-carrypass cases)
- r35: (verifier) main reuses the name, retires it, both merged: main's record read as the branch's (fixed: rmm-reusefix and rmm-reusepass cases)
- r36: (verifier) both sides edited and retired: the later clone hid the head's debt (fixed: rmm-apart case)
- r37: (verifier) rmm-mretire merged an empty main commit against the plan's Acceptance (fixed: main brings a record)
- r38: (verifier) pass over c02bec93..63dd46be: 5 findings (no change)
- r39: (verifier) a clone that settled two edits and retired: the dropped side was read, debt lost or false (fixed: rmm-settledfix and rmm-settledpass cases)
- r40: (verifier) the file live at the tip was not what was read (fixed: rmm-keptfix and rmm-keptclean cases)
- r41: (verifier) rm_reuse does not bring the record the plan's Acceptance asks for (fixed: Acceptance names the exception, main's own.md is that case's subject)
- r42: (verifier) the fuzz number cannot be re-run (fixed: claim removed)
- r43: (verifier) "only ancestry" overstated the code, a tie-break was a proxy (fixed: tie-break gone, text rewritten)
- r44: (verifier) pass over 8d14fbff..f936b2f2: 3 findings (no change)
- r45: (verifier) a clone's merge drops the head's own version, retires, is pulled: debt lost or false (fixed: rmm-overfix, rmm-overpass and rmm-overback cases)
- r46: (verifier) "needs no pick, except where two sides never met" is false (fixed: comment and Decisions rewritten)
- r47: (verifier) the first parent is a stale clone's when the clone pulls (fixed: the limit is stated in the comment and Decisions, same answer as before the branch)
- r48: (verifier) pass over ea28789a..dc69869e: 4 findings (no change)
- r49: (verifier) both sides had the other's version: the first parent was read though the merge base decides, debt lost or false (fixed: rmm-refusedpass and rmm-refusedfix cases)
- r50: (verifier) "history holds no answer" was false for r49's shape (fixed: comment and Decisions rewritten)
- r51: (verifier) the random-history number cannot be re-run (fixed: claim removed)
- r52: (verifier) versions were compared by commit, not content (fixed: content, as git compares; the same text cherry-picked on both sides with no common version stays the limit above)
- r53: (verifier) pass over dc69869e..b6a85545: 3 findings (no change)
- r54: (verifier) two merge bases that disagree: the first parent was read though git merges the bases first, debt lost or false (wontfix: the human accepted it as a limit, option 1; those two cases are gone)
- r55: (verifier) the comment called that shape an unsettled conflict (fixed: the comment names it a known limit)
- r56: (verifier) a merge base outside the range was never compared (wontfix: part of the same limit)
- r57: (verifier) pass over b6a85545..0d5137cf: 6 findings, r58 to r60 reproduced (no change)
- r58: (verifier) main retires an inherited record, both sides merge main: the owed fix is lost, b6a85545 kept it (fixed: b6a85545's rule back, rmm-inherited case)
- r59: (verifier) main reuses the file name, both sides merge main: the same loss (fixed: rmm-crossreuse case)
- r60: (verifier) three merge bases are merged each against the first, not one after another: the same loss (fixed: rmm-three case)
- r61: (verifier) r56 has no test that fails without it (wontfix: that code is gone again; a base outside the range compares as no version, part of the limit)
- r62: (verifier) `ci` red on churn at 0d5137cf (no change)
- r63: (verifier) the version rule was rewritten eight times and this round broke more: compare with git's own merge, not another patch (wontfix: the human chose b6a85545's rule and a written limit, option 1)
- r64: (challenger) no line on the base answers the question; the git-merge route belongs among the options (fixed: option 2)
- r65: (verifier) pass over 021965a7..ab0b532b: 3 findings (no change)
- r66: (verifier) `ci` without `JOHARNESS_CHURN_LIMIT=0` is red on churn, on GitHub too (no change: the human lifted the ceiling for this branch)
- r67: (verifier) a record renamed after its fix: the printed merge base is the rename's parent, after the fix; main prints the right one, reproduced (wontfix: filed #1071, the human chose to merge)
- r68: (verifier) no case pins the accepted limit (no change: accepted by the human, option 1)

## Blockers

None.

## Where to look

- `joharness.sh:fb_workstream`, `joharness.sh:review_repass_owed`.
