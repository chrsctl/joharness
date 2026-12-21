---
plan: frontmatter-conflict-markers-red
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
issue: none
scope: shared:joharness.sh, shared:.agents/harness/selftest/ci-graph-lint.sh, shared:.agents/docs/graph.md
---

## Goal

`ci` passes a node file whose frontmatter carries committed merge-conflict
markers, and graph lint states one side's `needs:` as the edge. `finish`
certifies such a head. Make graph lint red on it.

## Scope

- `joharness.sh` — graph lint reds every node file it walks (`docs/plans/`,
  `docs/research/`, `docs/handover/`, `docs/product/`, through `lint_nodes`)
  when either holds in its frontmatter:
  - a line starts with a conflict marker: `<<<<<<<`, `|||||||`, `=======` or
    `>>>>>>>`, seven characters then a space, a CR or end of line. Line 1
    being a marker counts, though the frontmatter then has no opening `---`.
  - a key appears twice (`^<key>:` at line start).

  One `DEAD <path>: …` line per file, naming the line number. Frontmatter =
  line 2 to the next `---` line, as `gr_fields` reads it.
- `.agents/harness/selftest/ci-graph-lint.sh` — cases below, each red without
  the change.
- `.agents/docs/graph.md` — the Rules bullet "Lint green is no proof an edge is
  single-valued" becomes the rule `ci` now enforces.

## Assumptions

- A1: a frontmatter reader keeps a key's first value and skips other lines —
  evidence: `joharness.sh:gr_fields` (`if (i in v) continue`) — confidence: high
- A2: no node on `main` holds a duplicate frontmatter key, so the new red
  breaks no current tree here — evidence: run the new check on the branch's
  base (`./joharness.sh ci`, graph lint stage) — confidence: high

## Out of scope

- A scan of node bodies or of every tracked file. A node body may quote a
  marker at line start (a fenced example of a conflict), and `=======` is a
  Markdown setext underline.
- Changing what `gr_fields` returns, or any scheduling reader. `ci` is the gate.

## Acceptance

- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.
- New selftest cases, each asserting the `DEAD` line: a plan with a conflicted
  `needs:` naming two existing plans; the same in a workstream file; a
  duplicate key with no marker; a marker on line 1. One refuting case: a node
  whose BODY quotes all marker forms inside a code fence stays green.
- SHIPS: in a consumer, after sync, `./joharness.sh ci` graph lint reds a
  committed conflicted plan frontmatter.

## Where to look

- `joharness.sh:lint_graph` — the walk over node files.
- `joharness.sh:gr_fields` — what counts as frontmatter.
- `.agents/harness/selftest/ci-graph-lint.sh:lint_section` — fixture helpers.

## Traps

- A consumer's plain document under `docs/research/` is not a node: read
  `joharness.sh:lint_graph`'s node test before redding one.
- Harness names no environment; `joharness.sh` stays bash 3.2 safe.
