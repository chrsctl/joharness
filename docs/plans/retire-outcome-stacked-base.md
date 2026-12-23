---
plan: retire-outcome-stacked-base
urgency: normal
agent: sonnet
effort: high
needs: fast-lane-merge-ref
requirement: none
issue: 983
scope: shared:joharness.sh, .agents/harness/selftest/retire-outcome.sh, .agents/harness/selftest/fast-lane.sh
---

## Goal

A pull request whose base is not `main` (stacked) still reds `retire outcome`
on its merge ref after the empty repair commit: the merge-ref detection
compares `HEAD^1` with `origin/main` only, so the branch's line is not walked
(issue 983).

## Scope

- `joharness.sh` — the merge-ref detection (`merge_ref_tip` after
  `fast-lane-merge-ref`): when `GITHUB_BASE_REF` is set and
  `origin/$GITHUB_BASE_REF` resolves, the two ancestry conditions compare
  against that ref; otherwise against the caller's ref, as today. Only the tip
  detection: each lint's merge-base stays against
  `origin/${HANDOVER_BASE_BRANCH:-main}`.
- `.agents/harness/selftest/retire-outcome.sh` — cases below. `rj` sets
  `GITHUB_BASE_REF=''`, so the runner's own value never reaches a case.
- `.agents/harness/selftest/fast-lane.sh` — `fj` clears it the same way.

## Assumptions

- A1: on a stacked pull request's merge ref `HEAD^1` is not an ancestor of `origin/main` — evidence: `joharness.sh:lint_retire_outcome` — confidence: high (reproduced by the clerk, 2026-12-23: branch green, merge ref `deletes docs/plans/p.md with no Outcome: trailer`)
- A2: GitHub Actions sets `GITHUB_BASE_REF` on `pull_request` runs and checkout `fetch-depth: 0` fetches that branch — evidence: `.github/workflows/ci.yml:fetch-depth`; the variable is GitHub's documented default, nothing in this repo reads it today — confidence: medium

## Out of scope

- `.github/workflows/`: core path, and no change is needed there.
- Whether stacked pull requests should exist.

## Acceptance

- New case: a stacked branch (plan delete with no trailer, then the empty
  repair), merged `--no-ff` detached onto its base branch, `GITHUB_BASE_REF`
  set to that branch: no `Outcome` line. It FAILS with the old detection.
- New case: the same without the repair is still red.
- Existing cases 25 to 28 pass unchanged.
- `JOHARNESS_SELFTEST=always ./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.
- SHIPS: consumers run this `ci`; the cases above run in their scratch repo.

## Where to look

- `joharness.sh:lint_retire_outcome` — the detection.
- `.agents/harness/selftest/retire-outcome.sh:roo_merge_ref` — builds the merge ref, on `main` only today.

## Traps

- `fast-lane-merge-ref` lands first and moves the detection; edit it once, there.
- `finish-map-pipe` and `blocked-question-has-an-item` also edit `joharness.sh`.
- A stacked base ref must be pushed in the fixture, or `origin/<it>` does not resolve.
