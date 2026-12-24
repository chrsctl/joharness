---
plan: handover-node-not-a-file
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: 1069
scope: shared:joharness.sh, .agents/harness/selftest/ci-graph-lint.sh
---

## Goal

`ci` must red a node under `docs/handover/` that is not a readable file: a
directory, or a symlink to one, named `*.md` passes today with only a "no
status" warning, so no claim is read from it and nothing stops the merge
(issue 1069).

## Scope

- `joharness.sh:lint_graph` — in the loop fed by `lint_nodes docs/handover`,
  after the count: a node failing `-f` and `-r` gets
  `lint_red "${rel}: unreadable — not a readable file, so no claim is read from it"`
  and `continue`. Same test as the research loop in the same function.
- `.agents/harness/selftest/ci-graph-lint.sh` — the cases under Acceptance,
  beside the existing `directory node:` cases.

## Assumptions

- A1: a committed directory `docs/handover/x.md/` holding a file leaves
  `ci` green — evidence: scratch clone at origin/main 8e76b83f,
  `./joharness.sh ci` printed `ci: pass` (2026-12-24) — confidence: high
- A2: a committed symlink `docs/handover/y.md` to a directory prints only
  `warn docs/handover/y.md: no status` — evidence: same clone,
  `./joharness.sh ci -v` (2026-12-24) — confidence: high

## Out of scope

- The plan, research and requirement loops: they red this already.
- `lint_ws_content`, `lint_ws_in_diff` and the other workstream readers.
- `curate`: plan `curate-directory-node-skipped`.

## Acceptance

- New selftest case: a handover directory node prints
  `docs/handover/d?y.md: unreadable`. FAILS without the fix.
- New selftest case: a handover symlink to a directory prints
  `docs/handover/s?y.md: unreadable`. FAILS without the fix.
- The existing dangling, directory-node and awk-log cases stay green.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed.
- Consumer check (this SHIPS): commit a directory `docs/handover/x.md/`
  holding a file, run `./joharness.sh ci` — the graph lint reds it.

## Where to look

- `joharness.sh:lint_graph` — the `docs/handover` loop.
- `joharness.sh:node_in` — why the fields read empty today.
- `.agents/harness/selftest/ci-graph-lint.sh` — `directory node:` cases.

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
