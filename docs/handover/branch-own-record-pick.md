---
workstream: branch-own-record-pick
status: in-progress
branch: claude/branch-own-record-pick
pr: none
plan: branch-own-record-pick
issue: 1046
session: https://claude.ai/code/session_01J1YMK6FVYnVp4vhpMKrJaV
agent: opus
updated: 2026-12-24
next: Retire, open the pull request, run finish, merge
---

## Goal

`review` and `feedback` read the branch's own workstream record, not another
file that sorts before it (issue 1046).

## Decisions

- A1: confirmed — the A1 case in selftest `review` is red on origin/main's
  `joharness.sh`, as is the plan-checker's scratch repo (2026-12-24).
- A2: confirmed — same two sources.
- Topological line, not date, orders two writes: `fb_last_write` refuses dates
  because a stale clone can be last.
- Review rounds undid each other's fix, so the design was settled again instead
  of patched. The merge base may err old, never new: its walk reads candidate
  files, it does not detect moves. "Added" is a file's first event in the range.
- Renaming an inherited record takes it over: every way to recognise it made new
  wrong picks (#1077).
- The pick is the same as origin/main's on its last 120 merged edges
  (2026-12-24, both `fb_workstream_at` run over `git log --first-parent --merges -120`).

## Rejected

- "Held" = present at the merge base: main retiring the file moves that base,
  and the inherited record then reads as the branch's.
- Git rename detection, or the finding's text at the parent commit, to find the
  old name: a copy, a second dropped record, a delete then an add, or a reword
  each hid the fix.
- An inherited record under a new name known by its finding text: a second
  rename, a delete then an add, or a generic finding shared by two records each
  gave a wrong pick (#1077).

## Review

- r1: (plan-checker) no main merge base is computed in fb_workstream_at (fixed: plan Scope, `merge-base --all`)
- r2: (plan-checker) "written last" is undefined (fixed: plan Scope, topological line)
- r3: (plan-checker) "old names" has no mechanism (fixed: plan Scope)
- r4: (plan-checker) the walk is wrong only when the new name is picked, no red case covers it (fixed: plan Scope and Acceptance, a case)
- r5: (plan-checker) the inherited-only case does not say it is a guard (fixed: plan Acceptance)
- r6: (plan-checker) two Acceptance bullets name no command (no change: the first is a fixture rule, `ci` runs the second)
- r7: (plan-checker) merge-commit-finding-reads edits the same lines (no change: both scopes say `shared:`, the later one merges)
- r8: (plan-checker) upstream and clerk read the pick too (no change: both want the branch's own record, no reader wants another's)
- r9: (verifier) pass over 8e76b83f..a87ad88b: 6 findings (no change)
- r10: (verifier) an inherited record main has since retired counts as added, the branch's own debt hidden (fixed: added is read from the range's commits, rn-goneowes case)
- r11: (verifier) the same the other way, a debt not the branch's printed, stacked too (fixed: rn-gonepass case)
- r12: (verifier) a rename done as copy then delete hides the fix (fixed: moved finding found by text, rn-copy case)
- r13: (verifier) git pairs the wrong old file and the fix is hidden (fixed: rn-pair case)
- r14: (verifier) an inherited record renamed counts as added (wontfix: outside this plan now, filed #1077)
- r15: (verifier) the 1% threshold and the finding check have no test (fixed: both removed, each half of the new check is red when cut)
- r16: (verifier) pass over a87ad88b..3c0783a6: 7 findings (no change)
- r17: (verifier) an inherited record deleted and restored counts as added (fixed: first event in the range, rn-restored case)
- r18: (verifier) delete then add, or a reworded copy, hides the fix (fixed: the walk reads every record the branch added, rn-gap and rn-copyword cases)
- r19: (verifier) an inherited record renamed with an edit, or copied then deleted, counts as added (wontfix: outside this plan now, filed #1077)
- r20: (verifier) a second own record reusing an id names an older merge base than needed (wontfix: the safe direction, a wider pass; a narrower rule hid fixes twice)
- r21: (verifier) the 90% threshold has no test (fixed: removed)
- r22: (verifier) two ranks of the pick have no test (fixed: one rank removed, rn-side and rn-taken cases for the others)
- r23: (verifier) r11 claims a stacked case that was not there (fixed: stacked case added)
- r24: an inherited record with no finding in it, renamed, counts as added (wontfix: the same limit, filed #1077)
- r25: (verifier) pass over 7269aa00..715b63d8: 8 findings (no change)
- r26: (verifier) taken over and then renamed, the walk misses the old name (fixed: files the line deleted are read, rn-here case)
- r27: (verifier) an inherited record fixed, then renamed, hides the fix (fixed: the same, rn-inhfix case)
- r28: (verifier) an inherited record renamed twice, or deleted then added, counts as added (wontfix: outside this plan now, filed #1077)
- r29: (verifier) the rank "edited one the range added" was removed (fixed: restored, rn-goeson case)
- r30: (verifier) a generic finding shared with a deleted record drops the branch's own (fixed: the text comparison is removed)
- r31: (verifier) ci red, two numbers in this file's issue field (fixed: one number)
- r32: (verifier) the "gone" check and the takeover fallback have no test (fixed: check removed, rn-after case for the fallback)
- r33: merge of origin/main brought merge-commit adds (#1040) to the same function (fixed: fb_added reads them too, rn-mergeadd case)
- r34: (verifier) pass over c3f4916e..3ba2412d: 6 findings (no change)
- r35: (verifier) a copy that leaves its original, or a rename inside the takeover merge, hides the fix (fixed: the finding's line is searched in every record too, the older write counts; rn-inhcopy, rn-takecopy, rn-inmerge cases)
- r36: (verifier) a README added in docs/handover turns off the takeover fallback (fixed: gr_docs filter, a case)
- r37: (verifier) a second record the branch adds hides the first one's debt (wontfix: outside this plan, which orders by last write, filed #1077)
- r38: (verifier) a rename pulled from a clone loses to the old name this line added (wontfix: outside this plan, which keeps the two lists and their order, filed #1077)
- r39: git prints a merge that wrote nothing under -c with -S, and the walk could take it for the fix (fixed: only a commit with a file listed counts)
- r40: (verifier) pass over 1be869e7..429be27c: 4 findings, no regression (no change)
- r41: (verifier) a copy that words the finding differently and leaves its original still hides the fix, so r35 holds for identical lines only (wontfix: outside this plan, the same before it, filed #1077)
- r42: (verifier) the searched line is the first with that id in the whole file, not the one that owes (wontfix: filed #1077)
- r43: (verifier) the common-ancestor step for two parallel writes has no test (wontfix: it only widens the pass, filed #1077)
- r44: (verifier) a finding with no id gives an empty search text (wontfix: the result is the merge base, wider and harmless, filed #1077)

## Blockers

None.

## Where to look

- `joharness.sh:fb_workstream_at` — picks the record; every reader goes through it.
- `joharness.sh:review_repass_owed` — walks for the fix commit.
