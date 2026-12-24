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
1065, r2 of plan `docs-node-directory-escaped`). A `docs/research/` one passes
the same way in a consumer, counted as a document: red it too.

## Scope

- `joharness.sh:lint_graph` — the two `[ -r "${ROOT}/${rel}" ]` tests behind
  the `unreadable` red (plan loop and requirement loop) become
  `[ -f ... ] && [ -r ... ]`. Message and exit behaviour stay as they are.
- `joharness.sh:lint_graph`, research loop — at the top of the loop, a node
  that fails that same test draws `lint_red "${rel}: unreadable"` (plus a short
  reason) and `continue`s, before the node-or-document split.
- `.agents/harness/selftest/ci-graph-lint.sh` — in the `directory node` cases
  for issue 1061, add the expectations under Acceptance. That fixture sets
  `JOHARNESS_CANONICAL=1`; add one run without it (a consumer).

## Assumptions

- A1: with `docs/product/x.md` a symlink to a directory, `lint_graph` returns
  0, prints no line naming it and counts `1 requirements` — evidence: scratch
  clone at origin/main 558a983d, `lint_graph` sourced from `joharness.sh`
  (2026-12-24) — confidence: high
- A2: `-r` is true for a readable directory, so neither test fires —
  evidence: `joharness.sh:lint_graph` — confidence: high
- A3: without `JOHARNESS_CANONICAL=1`, a `docs/research/*.md` directory symlink
  passes `lint_graph` with no line naming it — evidence: verifier scratch clone
  at 558a983d (2026-12-24) — confidence: high

## Out of scope

- Changing how the node is counted in the `edges sound` line.
- A new red in the handover loop.
- `curate`: plan `curate-directory-node-skipped`.

## Acceptance

- Selftest case: `ci` output names `docs/product/d?y.md` and, where symlinks
  work, `docs/product/s?y.md`, both as `unreadable`. FAILS without the fix.
- Selftest case: the output names `docs/plans/d?y.md` as `unreadable`. FAILS
  without the fix.
- Selftest case, conf without `JOHARNESS_CANONICAL=1`: the output names the
  `docs/research/` directory node as `unreadable`. FAILS without the fix.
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
