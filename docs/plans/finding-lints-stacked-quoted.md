---
plan: finding-lints-stacked-quoted
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: 1012
scope: shared:joharness.sh, shared:.agents/harness/selftest/review.sh
---

## Goal

A branch answers for its own review findings, and for all of them. Issue 1012:
on a stacked pull request's merge ref the three finding lints red the head for
the base branch's findings; and a workstream file with a non-ASCII name owes no
verifier re-pass.

## Scope

- `joharness.sh:lint_finding_markers`, `lint_finding_ids`,
  `lint_finding_routes` — measure against `lint_base_ref`, and leave out what a
  stacked head got from a merge of `main` (the walk: `^<lint_stacked_main>` with
  `--full-history`, as `review_repass_owed` does).
- `joharness.sh:lint_ws_content` — read a retired workstream file on a merge ref
  too: its `rev-list -1 HEAD -- <file>` follows the base parent and comes back
  empty. Its other callers, `lint_plans_in_diff` and `fin_promote`, keep their
  answers. This covers the `main`-based merge ref of the three lints as well.
- `joharness.sh:fb_workstream` — read file names unquoted
  (`core.quotePath=false`), so `docs/handover/café.md` is read.
- `.agents/harness/selftest/review.sh` — one case per point.

## Assumptions

- A1: `finding ids` and `finding verdicts` red a stacked head for the base's finding — evidence: scratch repo, `lower` adds `- bad finding no id`, merge ref of `upper` onto `lower`, `GITHUB_BASE_REF=lower ./joharness.sh ci` prints `ci: FAIL (2: finding ids, finding verdicts)` (2026-12-24) — confidence: high
- A2: `finding routes` takes the same base — evidence: `joharness.sh:lint_finding_routes`, `over="origin/${HANDOVER_BASE_BRANCH:-main}"` — confidence: high
- A3: a non-ASCII workstream name owes no re-pass — evidence: scratch repo, `docs/handover/café.md` holding `- r7: (verifier) y (fixed)`, `JOHARNESS_REVIEW=on ./joharness.sh review` prints no re-pass line (2026-12-24) — confidence: high

## Out of scope

- The `main`-based merge ref of the re-pass check: plan `repass-main-merge-ref`.
- Local runs on a stacked branch: stay measured on `main` (maintainer's answer
  on issue 1000).
- Other checks reading quoted names not named by issue 1012.

## Acceptance

- New selftest case: stacked merge ref, the base's finding with no id and no
  verdict, plus one with a verdict `lint_finding_routes` reds — `finding ids`,
  `finding verdicts` and `finding routes` stay green. FAILS without the fix.
- New selftest case: same shape, the finding added by the head — each of the
  three is still red. Once with the file in the tree, once with it retired
  before the merge. The retired one FAILS without the `lint_ws_content` change.
- New selftest case: a `main`-based merge ref, the file retired — each of the
  three is red, as on the branch head. FAILS without the fix.
- New selftest case: `docs/handover/café.md` with a fixed `(verifier)` finding —
  output holds `verifier re-pass owed: r7`. FAILS without the fix.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships to consumers.

## Where to look

- `joharness.sh:lint_base_ref`, `joharness.sh:lint_stacked_main` — the base.
- `joharness.sh:lint_retire_outcome` — how a stacked check uses both.
- `joharness.sh:fin_own_ws` — the branch's own files; already unquoted.
- `.agents/harness/selftest/review.sh:write_ws` — fixture helper.

## Traps

- A test for a fix must FAIL without it.
- A base that is not stacked must answer as before on a branch head.
- `lint_from_main` calls a file added then deleted `main`'s: never filter the
  head's retired files with it.
- `repass-main-merge-ref`, `printf-grep-q-harness-scripts` and
  `retire-outcome-odd-paths` also edit `joharness.sh`: reconcile.
