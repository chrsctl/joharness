---
workstream: repass-after-main-merge
status: in-progress
branch: claude/repass-after-main-merge
pr: none
plan: repass-after-main-merge
issue: 1031
session: https://claude.ai/code/session_01J1YMK3uWxstz46UWTiFViZ
agent: opus
updated: 2026-12-24
next: Take the review passes, then retire, open the pull request, finish and merge
---

## Goal

An owed verifier re-pass must not disappear because the branch merged a `main`
that changed something under `docs/handover/` (issue 1031).

## Decisions

- A1: confirmed — the new A1 case fails on origin/main d8509ae0.
- A2: confirmed — same walks, first parents only, find the file and the commit.
- A3: confirmed for the false and the lost debt — that patch fails 3 of the new
  cases.
- One FILE is the branch's own: one its first-parent line added or edited, never
  one it only deleted. Content and fix commit of that file come from every line
  not main's (`fb_workstream_at`). No such file = any the range holds, full
  history, so a taken-over debt survives a merge of main too.
- Every `fb_workstream` caller changes. `feedback` over 150 edges and `cleanup`
  print the same as before (2026-12-24).

## Rejected

- `--full-history ^origin/main` on every base: reads records of merged side
  branches (plan A3).
- First parents for the content and the `-S` walk too: a pull brings the fix or
  the retire on the second parent, so the merge base came out after the fix and
  the content stale (r8, r9).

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

## Blockers

None.

## Where to look

- `joharness.sh:fb_workstream`, `joharness.sh:review_repass_owed`.
