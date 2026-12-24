---
plan: curate-directory-node-skipped
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: 1064
scope: shared:joharness.sh, .agents/harness/selftest/curate-apply.sh
---

## Goal

`./joharness.sh curate` must not hand a plan node that is a directory, or a
symlink to one, to `awk`: gawk prints such a name raw, so C1 and bidi bytes in
it reach the terminal (issue 1064).

## Scope

- `joharness.sh:cmd_curate` — skip a node that is not a regular readable file
  before any `awk` or redirect opens it, in three loops fed by
  `lint_nodes docs/plans`:
  - the findings loop:
    `[ -f "${ROOT}/${rel}" ] && [ -r "${ROOT}/${rel}" ] || continue`;
  - BOTH requirement-peer loops (count and stems): the same test on `${prel}`,
    not `${rel}`, which there names the outer plan.
  The `--apply` loop and `curate_counts` need no edit: they read through
  `curate_scope_list`, which already uses `node_in`.
- `.agents/harness/selftest/curate-apply.sh` — the cases under Acceptance.

## Assumptions

- A1: under gawk 5.2.1 `curate` prints the raw name in `is a directory:
  skipped` warnings — evidence: scratch clone at origin/main 558a983d,
  `docs/plans/s<C1>y.md` symlinked to a directory, `./joharness.sh curate`
  with gawk as `awk` (2026-12-24) — confidence: high
- A2: under mawk the same run prints `awk: read error (Is a directory)` and
  counts the node as a free plan — evidence: same clone, system `awk`
  (2026-12-24) — confidence: high
- A3: `ci` already names such a node, escaped, so `curate` skipping it loses
  no report — evidence: `.agents/harness/selftest/ci-graph-lint.sh`, the
  `directory node` cases for issue 1061 — confidence: high

## Out of scope

- A new warning or finding line in `curate` for the node: `ci` reds it.
- `lint_nodes` itself: graph lint must keep seeing the node to red it.
- The queue hooks under `.agents/harness/`.
- A red for a directory requirement node: plan `directory-node-is-red`.

## Acceptance

- New selftest case: `docs/plans/` holds a directory named `*.md` and a
  symlink to a directory; `curate` and `curate --apply` run with the `awk`
  shim `ci-graph-lint.sh` uses for issue 1061 — the shim log is empty and the
  output holds no `Is a directory`. FAILS without the fix.
- The same fixture also holds two regular plans with `requirement: gone` and no
  `docs/product/gone.md` (`caplan` writes `requirement: none`; write these by
  hand). The peer loops open the node by redirect, which the shim cannot log:
  the `Is a directory` check is what catches it. FAILS with only the two peer
  guards removed.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships: a consumer runs
  `./joharness.sh curate` and sees no `awk` error for such a node.

## Escape

- Entry: answer in the pull request body.
- Gate: answer in the pull request body.
- Route: answer in the pull request body.

## Where to look

- `joharness.sh:cmd_curate` — the three loops.
- `joharness.sh:node_in` — the same file test, used by
  `curate_scope_list`.
- `.agents/harness/selftest/ci-graph-lint.sh:awkshim` — the shim to copy.

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
- Plans `directory-node-is-red`, `docs-names-non-ascii`,
  `repass-after-main-merge`, `merge-commit-finding-reads` and
  `branch-own-record-pick` also edit `joharness.sh`: a reconcile merge is
  expected.
