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
    `>>>>>>>`, seven characters then a space, a CR or end of line.
  - a key appears twice (`^<key>:` at line start).

  Line 1 being a marker is red too, checked BEFORE the research node test: that
  file has no opening `---`, so `gr_fields` reads nothing and a research node
  reads as a plain document. This one red applies to documents as well.

  One marker or duplicate-key `DEAD <path>: …` line per file, containing
  `conflict marker` or `duplicate key` and the line number. It adds to the
  other reds (a plan with a marker on line 1 is already red on each missing
  required key); it suppresses none. Frontmatter =
  line 2 to the next `---` line, as `gr_fields` reads it.
- `.agents/harness/selftest/ci-graph-lint.sh` — cases below. Every case
  asserting the new `DEAD` line (matched on its message, never on the path
  alone) fails without the change; the refuting case is green
  with and without it.
- `.agents/docs/graph.md` — the Rules bullet "Lint green is no proof an edge is
  single-valued" becomes the rule `ci` now enforces.

## Assumptions

- A1: a frontmatter reader keeps a key's first value and skips other lines —
  evidence: `joharness.sh:gr_fields` (`if (i in v) continue`) — confidence: high
- A2: no node on `main` holds a duplicate frontmatter key, so the new red
  breaks no current tree here — evidence: `for f in
  docs/{plans,research,handover,product}/*.md; do [ -f "$f" ] && awk 'NR==1&&$0!="---"{exit} NR>1&&$0=="---"{exit} match($0,/^[a-z-]+:/){k=substr($0,1,RLENGTH); if(s[k]++) print FILENAME, k}' "$f"; done`
  prints nothing — confidence: high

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
  duplicate key with no marker; a marker on line 1 of a plan; the same of a
  research node no plan routes to. One refuting case: a node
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
