---
plan: directory-node-is-red
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: 1065
scope: shared:joharness.sh, shared:.agents/harness/selftest/ci-graph-lint.sh
---

## Goal

A requirement node that is a directory, or a symlink to one, passes `ci` with
no line naming it and is counted as a requirement. `ci` must red it (issue
1065, r2 of plan `docs-node-directory-escaped`).

## Scope

- `joharness.sh:lint_graph` — the two `[ -r "${ROOT}/${rel}" ]` tests behind
  the `unreadable` red (plan loop and requirement loop) become
  `[ -f ... ] && [ -r ... ]`. Message and exit behaviour stay as they are.
- `.agents/harness/selftest/ci-graph-lint.sh` — in the `directory node` cases
  for issue 1061, add the expectations for `product`.

## Assumptions

- A1: with `docs/product/x.md` a symlink to a directory, `lint_graph` returns
  0, prints no line naming it and counts `1 requirements` — evidence: scratch
  clone at origin/main 558a983d, `lint_graph` sourced from `joharness.sh`
  (2026-12-24) — confidence: high
- A2: `-r` is true for a readable directory, so neither test fires —
  evidence: `joharness.sh:lint_graph` — confidence: high

## Out of scope

- Changing how the node is counted in the `edges sound` line.
- A new red in the research or handover loops: they already name such a node.
- `curate`: plan `curate-directory-node-skipped`.

## Acceptance

- Selftest case: `ci` output names `docs/product/d?y.md` and, where symlinks
  work, `docs/product/s?y.md`, both as `unreadable`. FAILS without the fix.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships: a consumer's
  `./joharness.sh ci` reds a directory requirement node.

## Where to look

- `joharness.sh:lint_graph` — the two tests.
- `joharness.sh:node_in` — reads such a node as empty.
- `.agents/harness/selftest/ci-graph-lint.sh:directory node` — the fixture,
  which already creates the product nodes.

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
- Plans `curate-directory-node-skipped`, `docs-names-non-ascii`,
  `repass-after-main-merge`, `merge-commit-finding-reads` and
  `branch-own-record-pick` also edit `joharness.sh`; `docs-names-non-ascii`
  also edits `ci-graph-lint.sh`: a reconcile merge is expected.
