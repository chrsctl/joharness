---
plan: retired-ws-after-main-merge
urgency: normal
agent: sonnet
effort: high
needs: finding-lints-stacked-quoted
requirement: none
serves: all
issue: 1027
scope: shared:joharness.sh, shared:.agents/harness/selftest/review.sh
---

## Goal

A branch still answers for a retired workstream file after it merges `main`.
Issue 1027: once that merge brought another `docs/handover/` change, the three
finding lints no longer see the file, and a red head turns green.

## Scope

- `joharness.sh:fin_own_ws` — walk the full history, so path simplification
  cannot drop the branch's own commits. For every caller: `bw_waived`,
  `fin_promote` and `lint_plans_in_diff` then see the file too, which is wanted.
- `.agents/harness/selftest/review.sh` — one case.

## Assumptions

- A1: the red is lost — evidence: scratch repo, `JOHARNESS_REVIEW=on`, branch
  adds and removes `docs/handover/a.md` holding `- no id no verdict`:
  `lint_finding_ids` and `lint_finding_markers` red; `main` adds another
  workstream file, branch merges it: both pass (2026-12-24) — confidence: high
- A2: history simplification is the cause — evidence: same repo,
  `git log --no-merges --diff-filter=A base..HEAD -- docs/handover` prints
  nothing, with `--full-history` prints `docs/handover/a.md` — confidence: high
- A3: plan `finding-lints-stacked-quoted` does not fix it — evidence: same run
  on branch `manage/finding-lints-stacked-quoted`, same two passes (2026-12-24) — confidence: high

## Out of scope

- A file first added in a merge commit: plan `finding-lints-three-holes`.
- Other walks over `docs/handover/`.

## Acceptance

- New selftest case: the A1 shape, plus a `(wontfix: pre-existing)` bullet —
  `finding ids`, `finding verdicts` and `finding routes` red after the merge of
  `main`. FAILS without the fix.
- The existing stacked and merge ref cases in that selftest pass.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships to consumers.

## Escape

Answered in the pull request body, each with its command:

1. Entry — which merge introduced it? Bisect, or say why not.
2. Gate — which check should have caught it, and why did it pass?
3. Route — the gate is this repo's: the new selftest case.

## Where to look

- `joharness.sh:fin_own_ws` — the walk.
- `joharness.sh:lint_ws_content` — reads the retired file.
- `.agents/harness/selftest/review.sh:write_ws` — fixture helper.

## Traps

- A test for a fix must FAIL without it.
- A stacked head still leaves out what a merge of `main` brought: keep the
  exclusion the needed plan added.
- `finding-lints-three-holes` edits the same walk: reconcile.
