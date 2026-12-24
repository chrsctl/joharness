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
- Read the branch's own line (`--first-parent`) before the old walk, which stays
  as the fallback. In `fb_workstream` for every caller, so `feedback` and
  `upstream` recover such a record too (150 edges: 1354 -> 1355 findings, rest
  equal, 2026-12-24).
- Content is read with merges, names without: a pull of the same branch can
  bring the newer version, a merge of main must not bring its names.

## Rejected

- `--full-history ^origin/main` on every base: reads records of merged side
  branches (plan A3).

## Review

- r1: (plan-checker) no case catches a merge base too old: a side branch's earlier `r7` (fixed: rmm-late case, plan Acceptance)
- r2: (plan-checker) the plan does not say where `aside.md` is retired, and the answer changes which fixes pass (fixed: plan Acceptance, both shapes covered)
- r3: (plan-checker) the plan does not say whether the other `fb_workstream` callers change (fixed: plan A4, all of them)
- r4: (plan-checker) "the branch's own" commits undefined (fixed: plan A4, first parents)
- r5: (plan-checker) A1 with `TEMPLATE.md` misses a fix that reads main's records (fixed: main now brings a fixed finding in `amain.md`)
- r6: (plan-checker) only one Acceptance item says what fails (wontfix: measured on the old code and the A3 patch, see Decisions)
- r7: (plan-checker) queued `show-infile-text` edits `review_repass_owed` too (no change: both `shared:`)

## Blockers

None.

## Where to look

- `joharness.sh:fb_workstream`, `joharness.sh:review_repass_owed`.
