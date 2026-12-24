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
next: running 25m: ci and verify, output scratchpad ci.log; then retire and open the pull request
---

## Goal

A verifier re-pass that is owed must show on a `main`-based merge ref too
(issue 1011).

## Decisions

- A1: confirmed — the new case in `selftest/review.sh` failed before the fix
  (no `verifier re-pass owed: r7` on the `main`-based merge ref), 2026-12-24.
- A2: confirmed — reading from the branch head (`merge_ref_tip`) instead of the
  merge commit makes that case pass; the `main`-base walk is unchanged.

## Review

- r1: (verifier) a head that merged a `main` which changed `docs/handover/`
  loses its retired fixed finding, on head and merge ref; reproduces on
  `origin/main` ee7ff0aa, also /code-review high (wontfix: outside the item,
  #1031)
- r2: (verifier) with two merge bases (criss-cross) a merge ref now owes what
  the branch head owes, for a record not the branch's (no change: the plan asks
  for the branch head's answer)
- r3: (verifier) pass over ed18960e..50c1aeaf: 5 findings (no change)
- r4: (verifier) full history on a `main` base read merged side branches' records
  (debt lost, false debt, discarded version, old merge base) and contradicted A2
  (no change: 50c1aeaf reverted whole; recorded on #1031)

## Blockers

None.

## Where to look

- `joharness.sh:review_repass_owed`, `joharness.sh:merge_ref_tip`
- `.agents/harness/selftest/review.sh`, stacked merge ref section
