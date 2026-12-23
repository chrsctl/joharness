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
(issue 983). The fast lane shares that detection after `fast-lane-merge-ref`,
so it has the same gap.

## Scope

- `joharness.sh` — one choice of base ref for `lint_retire_outcome` AND
  `lint_fast_lane`/`fast_lane_ws`: `origin/$GITHUB_BASE_REF` when
  `GITHUB_BASE_REF` is set, resolves, and `HEAD` is a merge ref of it (the
  `merge_ref_tip` conditions against that ref); otherwise
  `origin/${HANDOVER_BASE_BRANCH:-main}`, as today. The chosen ref serves BOTH
  the lint's merge-base and the tip detection. Tip alone is wrong: the base
  branch's own commits stay in `base..HEAD` but leave the repair walk, so a
  stacked branch reds on a repair its base already made.
- `.agents/harness/selftest/retire-outcome.sh` — cases below. `rj` passes
  `GITHUB_BASE_REF="${ROO_BASE_REF:-}"`, so the runner's own value never
  reaches a case and a case can set one. `roo_merge_ref` takes the base
  branch as an optional second argument, default `main`.
- `.agents/harness/selftest/fast-lane.sh` — cases below; `fj` passes
  `GITHUB_BASE_REF="${FAST_BASE_REF:-}"` the same way.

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
- New case: the base branch gains, AFTER the stack is cut, a plan delete with
  no trailer and its empty `Outcome:` repair; the stacked branch touches no
  plan. On the merge ref onto that base: no `Outcome` line.
- New case in `fast-lane.sh`: a stacked `plan: fast` branch with 1 file, its
  claim retired, the base branch gaining 3 files after the cut: on the merge
  ref the stage is green at 1 of 3 files.
- Existing cases 25 to 28 pass unchanged.
- `JOHARNESS_SELFTEST=always ./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.
- SHIPS: in a synced consumer, `grep -c GITHUB_BASE_REF joharness.sh` prints 1
  or more and `./joharness.sh ci` passes.

## Where to look

- `joharness.sh:lint_retire_outcome` — the detection.
- `.agents/harness/selftest/retire-outcome.sh:roo_merge_ref` — builds the merge ref, on `main` only today.

## Traps

- `fast-lane-merge-ref` lands first and moves the detection; edit it once, there.
- `finish-map-pipe` and `blocked-question-has-an-item` also edit `joharness.sh`.
- A stacked base ref must be pushed in the fixture, or `origin/<it>` does not resolve.
