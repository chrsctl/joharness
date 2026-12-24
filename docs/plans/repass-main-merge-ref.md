---
plan: repass-main-merge-ref
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: 1011
scope: shared:joharness.sh, shared:.agents/harness/selftest/review.sh
---

## Goal

A verifier re-pass that is owed must show on a `main`-based merge ref too. That
is what a `pull_request` run checks out. Issue 1011: there, a workstream file
the branch wrote and then retired is not read, so the `verifier re-pass owed:`
line is missing. Pull request 1013 fixed the stacked base only.

## Scope

- `joharness.sh:review_repass_owed` — on a merge ref of its base, read the
  branch's own commits: the same answer as on the branch head, for a `main`
  base as for a stacked one. The merge base it prints is the branch head's.
- `.agents/harness/selftest/review.sh` — one case for the `main`-based merge ref.

## Assumptions

- A1: the line is missing on a `main`-based merge ref — evidence: scratch repo, `JOHARNESS_REVIEW=on ./joharness.sh review`, `verifier re-pass owed: r7` on the branch, no such line after `git merge --no-ff` onto detached `main` (2026-12-24) — confidence: high
- A2: the cause is history simplification: `fb_workstream` passes `--full-history` only when `$not` is set, and `lint_stacked_main` prints nothing for a `main` base — evidence: `joharness.sh:fb_workstream`, `joharness.sh:lint_stacked_main` — confidence: medium

## Out of scope

- `fb_workstream`'s other callers: they read branch tips, not merge refs.
- The finding lints' merge base and non-ASCII names: plan
  `finding-lints-stacked-quoted`.

## Acceptance

- New selftest case: branch writes `- r7: (verifier) y (fixed)`, retires the
  file, merged `--no-ff` onto detached `main` — `review` output holds
  `verifier re-pass owed: r7`. FAILS without the fix.
- The existing stacked cases in `.agents/harness/selftest/review.sh` pass.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships to consumers.

## Escape

Answered in the pull request body, each with its command:

1. Entry — which merge introduced it? Bisect, or say why not.
2. Gate — which check should have caught it, and why did it pass?
3. Route — the gate is this repo's: the new selftest case.

## Where to look

- `joharness.sh:review_repass_owed` — `over`, `main`, `base`, the `git log -S`.
- `joharness.sh:merge_ref_tip` — tells a merge ref from a head.
- `.agents/harness/selftest/review.sh:write_ws` — fixture helper.

## Traps

- A test for a fix must FAIL without it.
- A head that merged `main` into itself is not a merge ref: keep its answer.
- `finding-lints-stacked-quoted`, `printf-grep-q-harness-scripts` and
  `retire-outcome-odd-paths` also edit `joharness.sh`: reconcile.
