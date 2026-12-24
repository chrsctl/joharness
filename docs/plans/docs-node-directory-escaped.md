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
`ci` must never open such a node: it reads as empty, like a dangling symlink,
and only the escaped `DEAD` / `warn` lines name it.

## Scope

- `joharness.sh` — `node_in`, `lint_frontmatter`, `lint_anchors`: open a node
  only when it is a regular file (symlinks followed) and readable
  (`[ -f … ] && [ -r … ]`).
- `.agents/harness/selftest/ci-graph-lint.sh` — a case beside "dangling
  nodes": for each of `docs/plans`, `docs/research`, `docs/handover`,
  `docs/product`, a symlink to a directory with a C1 byte in its name (skip
  where `ln -s` fails). Run `ci -v` with an `awk` shim first on `PATH` that logs
  every argument under `docs/` that is a directory, then execs the real awk
  (resolve it with `command -v awk` BEFORE prepending; write the shim to a new
  file, never through an existing symlink). Assert the log is empty, graph lint
  names each node escaped, and no line holds the raw byte.

## Assumptions

- A1: `lint_frontmatter` and `section_paths` / `anchor_refs` (through
  `lint_anchors`) receive the directory path as an awk argument — evidence:
  `joharness.sh:lint_frontmatter`, `joharness.sh:lint_anchors`; a logging awk
  wrapper on main 20ddd281 recorded both programs with a directory argument —
  confidence: high
- A2: under gawk, `ci` prints `gawk: warning: command line argument
  '<path>' is a directory: skipped` with the name's bytes raw — evidence: run
  on main 20ddd281 with gawk as `awk`, symlinks under `docs/plans` and
  `docs/research` — confidence: high
- A3: mawk prints no name, so a test asserting only on output cannot fail
  without the fix where `awk` is mawk; the shim can — evidence: issue #1061
  body — confidence: medium

## Out of scope

- `awk` reads of `docs/` outside `ci`.
- Making a directory node a new lint red of its own. The reds for its missing
  fields already fire.
- Installing gawk in any check or setup.

## Acceptance

- New selftest case — passes; with the `joharness.sh` change reverted, its
  "log is empty" assertion FAILS under the container's default awk.
- `./joharness.sh ci` — `ci: pass`, on canonical and in a consumer (SHIPS).
- `./joharness.sh verify` — `0 failed`.

## Where to look

- `joharness.sh:node_in` — the `-r` test a directory passes.
- `joharness.sh:lint_frontmatter` — its own `-r` test, not through `node_in`.
- `joharness.sh:lint_anchors` — its own `-r` test before `anchor_paths` and
  `anchor_refs`.
- `joharness.sh:lint_plans_in_diff` — opens plans through `node_in`; `grep`
  would name a directory too.
- `.agents/harness/selftest/ci-graph-lint.sh:dangling nodes` — the fixture to
  sit beside, and its cleanup.

## Traps

- `.agents/harness/` names no specific environment.
- Plans `branch-own-record-pick`, `docs-names-non-ascii`,
  `merge-commit-finding-reads` and `repass-after-main-merge` also edit
  `joharness.sh`; `docs-names-non-ascii` also edits `ci-graph-lint.sh`. Merge
  `origin/main` in; never force-push.
