---
plan: finding-lints-three-holes
urgency: normal
agent: sonnet
effort: high
needs: finding-lints-stacked-quoted
requirement: none
serves: all
issue: 1028
scope: shared:joharness.sh, shared:.agents/harness/selftest/review.sh, shared:.agents/harness/selftest/broken-windows.sh
---

## Goal

Three holes in how a branch's own workstream files are found (issue 1028): a
non-ASCII name reads as inherited, a retired `window` waiver is lost on a
merge ref, and a file first added in a merge commit escapes the finding lints.

## Scope

- `joharness.sh:lint_ws_in_diff` — read file names unquoted
  (`core.quotePath=false`).
- `joharness.sh:bw_waived` — on a merge ref of `lint_base_ref`, ADD the
  waivers of retired files found and read from `merge_ref_tip` (the tip
  arguments of `fin_own_ws` and `lint_ws_content` once
  `finding-lints-stacked-quoted` lands). Add to today's list, never replace it:
  on a stacked merge ref the base's live waivers must still count.
  `ci_broken_windows` keeps measuring from `origin/main`.
- `joharness.sh:fin_own_ws` — also list a file first added in a merge commit
  (new against every parent), not one a merge of the base brought.
- `.agents/harness/selftest/review.sh`,
  `.agents/harness/selftest/broken-windows.sh` — one case per point.

## Assumptions

- A1: `docs/handover/café.md`, `status: review`, one untagged finding:
  `review` says `inherited from origin/main`; the ASCII name gets the red —
  evidence: scratch repo, `JOHARNESS_REVIEW=on ./joharness.sh review` (2026-12-24) — confidence: high
- A2: a retired `window <path>` waiver: `ci_broken_windows` passes on the head,
  reds on the `--no-ff` merge ref — evidence: scratch repo (2026-12-24) — confidence: high
- A3: a file added in the branch's merge commit with `- no id no verdict`:
  `finding ids` and `finding verdicts` pass — evidence: scratch repo,
  `merge --no-commit`, add the file, commit (2026-12-24) — confidence: high
- A4: `--diff-merges=combined` lists that file — evidence: same repo, git 2.43.0 — confidence: medium

## Out of scope

- A retired file lost after a merge of `main`: plan `retired-ws-after-main-merge`.
- `lint_plans_in_diff` and `fin_promote` merge ref answers.
- `merge` commits' adds read by `lint_ws_in_diff`.

## Acceptance

- New selftest case: the A1 shape — output holds `none of them tagged
  (verifier), and this is the edge`. FAILS without the fix.
- New selftest case: the A2 shape on the merge ref — `broken windows` green.
  FAILS without the fix.
- New selftest case: stacked merge ref (`GITHUB_BASE_REF`), the base adds a
  marker and a live `window` waiver for it — `broken windows` stays green.
- New selftest case: the A3 shape, plus a `(wontfix: pre-existing)` bullet —
  `finding ids`, `finding verdicts` and `finding routes` red.
  FAILS without the fix.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships to consumers.

## Where to look

- `joharness.sh:lint_ws_in_diff`, `joharness.sh:bw_waived`,
  `joharness.sh:fin_own_ws`.
- `joharness.sh:merge_ref_tip`, `joharness.sh:lint_stacked_main` — tip, main.
- `.agents/harness/selftest/review.sh:write_ws` — fixture helper.

## Traps

- A test for a fix must FAIL without it.
- A merge of `main` into a stacked head brings files that are not the head's.
- `retired-ws-after-main-merge` edits the same walk, `show-c1-and-bidi` the
  same file: reconcile.
