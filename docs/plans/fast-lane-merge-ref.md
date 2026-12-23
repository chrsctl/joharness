---
plan: fast-lane-merge-ref
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
issue: 982
scope: shared:joharness.sh, .agents/harness/selftest/fast-lane.sh, .agents/harness/selftest/retire-outcome.sh
---

## Goal

A `pull_request` run checks out `refs/pull/N/merge`: detached, the base as
first parent. A `plan: fast` workstream file written and retired on the branch
is not found there, so `ci` prints `no plan: fast workstream file on this
branch` and the fast-lane bound is never checked on the check that gates the
merge (issue 982).

## Scope

- `joharness.sh` — move the merge-ref detection out of `lint_retire_outcome`
  into one function, `merge_ref_tip <base ref>`, printing `HEAD^2` or `HEAD`
  with the same five conditions. `lint_retire_outcome` calls it with `$over`;
  no behaviour change there. `fast_lane_ws` walks `"${base}..${tip}"` instead
  of `"${base}..HEAD"`, `tip` from the same function with
  `origin/${HANDOVER_BASE_BRANCH:-main}`.
- `.agents/harness/selftest/fast-lane.sh` — cases below.
- `.agents/harness/selftest/retire-outcome.sh` — only if a case there needs it.

## Assumptions

- A1: `fast_lane_ws` walks `--first-parent` from `HEAD`, so on the merge ref it never reaches the branch's commits — evidence: `joharness.sh:fast_lane_ws` — confidence: high (reproduced by the clerk, 2026-12-23: 5 files, branch reds, merge ref prints `no plan: fast workstream file on this branch`)
- A2: `lint_retire_outcome` already carries the detection — evidence: `joharness.sh:lint_retire_outcome`, `tip='HEAD^2'` — confidence: high
- A3: `fast_lane_paths` needs no change: merge-base of the merge ref with the base is the first parent — evidence: `joharness.sh:fast_lane_paths` — confidence: medium

## Out of scope

- A pull request whose base is not `main`: plan `retire-outcome-stacked-base`.
- `.github/workflows/ci.yml`: core path.

## Acceptance

- New case in `fast-lane.sh`: a `plan: fast` file written then retired, 4 or
  more other files, checked on a detached `git merge --no-ff` into main:
  `== fast lane` says `write a plan`. It FAILS with the old `joharness.sh`.
- New case: the same with 3 files on the merge ref is green and names the
  retired file.
- `JOHARNESS_SELFTEST=always ./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.
- SHIPS: consumers run this `ci`; the cases above run in their scratch repo.

## Escape

Entry, Gate, Route: answer in the PR body (`.agents/docs/plans.md`, Shape).

## Where to look

- `joharness.sh:fast_lane_ws` — the walk.
- `joharness.sh:lint_retire_outcome` — the detection to share.
- `.agents/harness/selftest/retire-outcome.sh:roo_merge_ref` — how a case builds a merge ref.
- `.agents/harness/selftest/fast-lane.sh:fast_ws` — fixture helper.

## Traps

- A detached checkout of a branch's own merge of a side branch is no merge
  ref: keep every condition (`retire-outcome.sh` cases 27, 28).
- `retire-outcome-stacked-base` edits the same function and needs this first.
- `finish-map-pipe` and `blocked-question-has-an-item` also edit `joharness.sh`.
- Never weaken an existing case to get green.
