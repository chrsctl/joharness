---
plan: docs-node-directory-escaped
urgency: normal
agent: sonnet
effort: low
needs: none
requirement: none
issue: 1061
scope: shared:joharness.sh, shared:.agents/harness/selftest/ci-graph-lint.sh
---

## Goal

A `docs/` node named `*.md` that is a directory, or a symlink to one, passes
the `-r` test, and `ci` hands its path to awk. gawk then prints the path raw in
a warning, so bidi or C1 bytes in the name reach the terminal (issue #1061).
`ci` must never hand such a node to awk or open it on stdin: it reads as empty,
and any line that names it names it escaped.

## Scope

- `joharness.sh` — `node_in`, `lint_frontmatter`, `lint_anchors`: open a node
  only when it is a regular file (symlinks followed) and readable
  (`[ -f … ] && [ -r … ]`).
- `.agents/harness/selftest/ci-graph-lint.sh` — a case beside "dangling
  nodes", under the same `JOHARNESS_CANONICAL=1` conf: for each of
  `docs/plans`, `docs/research`, `docs/handover`, `docs/product`, two nodes with
  a C1 byte in the name, a real directory holding one tracked file and a symlink
  to a directory (skip the symlink one where `ln -s` fails). Run `ci -v` with an
  `awk` shim first on `PATH` that logs every argument under `docs/` that is a
  directory, then execs the real awk (resolve it with `command -v awk` BEFORE
  prepending; write the shim to a new file, never through an existing symlink).
  Assert: the log is empty; the whole `ci -v` output has no `Is a directory` or
  `is a directory: skipped` and no raw byte; graph lint names the plans,
  research and handover nodes escaped. No name assertion for `docs/product`: a
  requirement has no required field, so no line need name it.

## Assumptions

- A1: `lint_frontmatter` and `section_paths` / `anchor_refs` (through
  `lint_anchors`) receive the directory path as an awk argument — evidence:
  `joharness.sh:lint_frontmatter`, `joharness.sh:lint_anchors`; a logging awk
  wrapper on main 20ddd281 recorded both programs with a directory argument —
  confidence: high
- A2: under gawk, `ci` prints a warning `command line argument '<path>' is a
  directory: skipped` with the name's bytes raw — evidence: run
  on main 20ddd281 with gawk as `awk`, symlinks under `docs/plans` and
  `docs/research` — confidence: high
- A3: mawk prints no name but does print `read error (Is a directory)`, so both
  the output assertion and the shim can fail without the fix there — evidence:
  verifier's fixture run on 20ddd281 (15 such lines unfixed, 0 fixed) —
  confidence: medium

## Out of scope

- `awk` reads of `docs/` outside `ci`.
- Making a directory node a new lint red of its own, or changing the
  `unreadable` guards in `lint_graph`.
- The `2>/dev/null` readers of a node (`cat`, `grep`): they print nothing.
- Installing gawk in any check or setup.

## Acceptance

- New selftest case — passes; with the `joharness.sh` change reverted, its
  "log is empty" assertion FAILS, and with only the `node_in` edit reverted its
  `Is a directory` assertion FAILS, both under mawk.
- `./joharness.sh ci` — `ci: pass`.
- SHIPS: in a scratch consumer (no `JOHARNESS_CANONICAL` line) holding a
  directory plan node, `ci -v` under the same shim leaves the log empty.
- `./joharness.sh verify` — `0 failed`.

## Where to look

- `joharness.sh:node_in` — the `-r` test a directory passes.
- `joharness.sh:lint_frontmatter` — its own `-r` test, not through `node_in`.
- `joharness.sh:lint_anchors` — its own `-r` test before `anchor_paths` and
  `anchor_refs`.
- `.agents/harness/selftest/ci-graph-lint.sh:dangling nodes` — the fixture to
  sit beside, and its cleanup.

## Traps

- `.agents/harness/` names no specific environment.
- Plans `branch-own-record-pick`, `docs-names-non-ascii`,
  `merge-commit-finding-reads` and `repass-after-main-merge` also edit
  `joharness.sh`; `docs-names-non-ascii` also edits `ci-graph-lint.sh`. Merge
  `origin/main` in; never force-push.
