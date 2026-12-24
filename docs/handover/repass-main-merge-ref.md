---
workstream: repass-main-merge-ref
status: in-progress
branch: claude/repass-main-merge-ref
pr: none
plan: repass-main-merge-ref
issue: 1011
session: https://claude.ai/code/session_01J1YMK4AswEaNqBFJnPtVnY
agent: sonnet
updated: 2026-12-24
next: Verify, review, retire, open the pull request
---

## Goal

A verifier re-pass that is owed must show on a `main`-based merge ref too
(issue 1011).

## Decisions

- A1: confirmed — the new case in `selftest/review.sh` failed before the fix
  (no `verifier re-pass owed: r7` on the `main`-based merge ref), 2026-12-24.
- A2: confirmed — reading from `merge_ref_tip` (no `--full-history` for a `main`
  base) makes that case pass; the walk from the merge commit was the cause.

## Review

- r1: (verifier) a head that merged a `main` which changed `docs/handover/`
  lost its retired fixed finding, on head and merge ref; pre-existing, also
  /code-review high (fixed: re-pass walks take full history for every base)
- r2: (verifier) with two merge bases (criss-cross) a merge ref now owes what
  the branch head owes, for a record not the branch's (no change: the plan asks
  for the branch head's answer)

## Blockers

None.

## Where to look

- `joharness.sh:review_repass_owed`, `joharness.sh:merge_ref_tip`
- `.agents/harness/selftest/review.sh`, stacked merge ref section
