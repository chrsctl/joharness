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

- `joharness.sh:lint_plans_in_diff`, `joharness.sh:review_report` and
  `joharness.sh:review_repass_owed` (the `review` step and `cmd_ci` call it,
  and it has its own `over`) — take
  the base ref from `lint_base_ref`, and leave out what a merge of `main`
  brought, the same way `lint_retire_outcome` and `lint_fast_lane` do
  (`lint_stacked_main`, `lint_merged_tree`, `lint_from_main`). All four names come
  from `retire-outcome-stacked-base`; use them as they landed, add no second
  base choice. `lint_plans_in_diff` keeps reading `docs/plans/RETIRED.md` from
  `origin/main`, not from the stack base: it shares `over` with the merge base
  today, so give the ledger its own ref.
- `review_report` lists every file `lint_nodes docs/handover` finds; keep that
  listing. A workstream file the branch did not write is named as inherited and
  reds nothing, including the edge-with-no-findings `rc=1`, on a stacked base
  only.
- `.agents/harness/selftest/retired-ledger.sh` and
  `.agents/harness/selftest/review.sh` — the cases below, each passing
  `GITHUB_BASE_REF` itself so the runner's value reaches no case.

## Assumptions

- A1: all three functions use `origin/${HANDOVER_BASE_BRANCH:-main}` — evidence: `joharness.sh:lint_plans_in_diff`, `joharness.sh:review_report`, `joharness.sh:review_repass_owed` (read at 17cf35fc) — confidence: high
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
  its base branch carrying a workstream file with
  `- r1: (verifier) x (fixed)`: on the merge ref with `JOHARNESS_REVIEW=on`,
  no `verifier re-pass owed` and `review` is not in the `ci: FAIL` list. The
  file is still listed. FAILS without the change.
- New case: as the one above, the base's file instead `status: review` with an
  empty `## Review`: the `review` step is green. FAILS without the change.
  The same file inherited from `main` on a branch based on `main`: the step
  reads as it does on `origin/main`.
- New case: a stacked head that merged `main`, where `main` gained a
  workstream file with `- r1: (verifier) x (fixed)`: no `verifier re-pass owed`
  on the merge ref. FAILS with the base ref changed and no `lint_from_main`.
- New case: a stacked head that merged `main`, where `main` gained a plan with
  no `## Assumptions` after the stack was cut: on the merge ref that plan is
  not reported. FAILS with the base ref changed and no `lint_from_main`.
- New case: a stem added to `docs/plans/RETIRED.md` on `main` after the stack
  was cut, re-added by the stacked branch: red `already retired`. FAILS if the
  ledger is read from the stack base.
- `JOHARNESS_SELFTEST=always ./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.
- SHIPS: in a synced consumer, for each of `lint_plans_in_diff`,
  `review_report` and `review_repass_owed`,
  `sed -n '/^<name>()/,/^}/p' joharness.sh | grep -c lint_base_ref` prints 1
  or more.

## Where to look

- `joharness.sh:lint_plans_in_diff` — the first base choice.
- `joharness.sh:review_report` — the second.
- `joharness.sh:merge_ref_tip` — what counts as a merge ref.

## Traps

- `retire-outcome-stacked-base` lands first; its helpers are the only base logic.
- `selftest-fixture-failure-reds` and `retire-outcome-stray-pipe` are queued in
  the same selftest tree or file; merge `origin/main` first if they landed.
- A stacked base ref must be pushed in the fixture, or `origin/<it>` does not resolve.
