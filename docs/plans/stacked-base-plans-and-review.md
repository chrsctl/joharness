---
plan: stacked-base-plans-and-review
urgency: normal
agent: sonnet
effort: high
needs: retire-outcome-stacked-base
requirement: none
issue: 1000
scope: shared:joharness.sh, .agents/harness/selftest/review.sh, .agents/harness/selftest/retired-ledger.sh
---

## Goal

On a stacked pull request's merge ref (base is not `main`), `plans on this
branch` and the `review` step still measure against `origin/main`, so the base
branch's plans and files count as the branch's own (issue 1000).
`retire-outcome-stacked-base` fixes that for `retire outcome` and `fast lane`
only.

## Scope

- `joharness.sh:lint_plans_in_diff` and `joharness.sh:review_report` — take
  the base ref from `lint_base_ref`, and leave out what a merge of `main`
  brought, the same way `lint_retire_outcome` and `lint_fast_lane` do
  (`lint_stacked_main`, `lint_merged_tree`, `lint_from_main`). Both names come
  from `retire-outcome-stacked-base`; use them as they landed, add no second
  base choice. `lint_plans_in_diff` keeps reading `docs/plans/RETIRED.md` from
  `origin/main`, not from the stack base.
- `.agents/harness/selftest/retired-ledger.sh` and
  `.agents/harness/selftest/review.sh` — the cases below, each passing
  `GITHUB_BASE_REF` itself so the runner's value reaches no case.

## Assumptions

- A1: both functions use `origin/${HANDOVER_BASE_BRANCH:-main}` — evidence: `joharness.sh:lint_plans_in_diff`, `joharness.sh:review_report` (read at 17cf35fc) — confidence: high
- A2: `lint_base_ref` and the three `lint_*` helpers land under those names — evidence: `git show origin/claude/retire-outcome-stacked-base:joharness.sh` (unmerged at planning time) — confidence: medium

## Issue remainder

- A local `ci` or `finish` on a stacked branch has no merge ref and measures
  against `main`. Question, on issue 1000: are local runs on a stacked branch
  supported, and may a session name the base the local merge gate uses?

## Out of scope

- Every other check that measures against `main` (`churn`, `broken windows`,
  the finding checks): the issue names two.
- Local runs: see Issue remainder.
- `.github/workflows/`: core path, no change needed.

## Acceptance

- New case: a stacked branch whose base branch added a plan with no
  `## Assumptions`, merged `--no-ff` detached onto that base with
  `GITHUB_BASE_REF` naming it: `plans on this branch` prints
  `no plan added on this branch`. FAILS without the change.
- New case: the same shape where the stacked branch adds that plan itself: red.
- New case: a stacked branch with no commit under `docs/handover/` of its own,
  its base branch carrying one: on the merge ref the `review` step does not
  name the base's workstream file. FAILS without the change.
- `JOHARNESS_SELFTEST=always ./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.
- SHIPS: in a synced consumer, `./joharness.sh ci` passes.

## Where to look

- `joharness.sh:lint_plans_in_diff` — the first base choice.
- `joharness.sh:review_report` — the second.
- `joharness.sh:merge_ref_tip` — what counts as a merge ref.

## Traps

- `retire-outcome-stacked-base` lands first; its helpers are the only base logic.
- `selftest-fixture-failure-reds` and `retire-outcome-stray-pipe` are queued in
  the same selftest tree or file; merge `origin/main` first if they landed.
- A stacked base ref must be pushed in the fixture, or `origin/<it>` does not resolve.
