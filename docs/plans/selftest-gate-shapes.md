---
plan: selftest-gate-shapes
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: 1014
scope: shared:.agents/harness/selftest.sh, shared:.agents/harness/selftest/selftest-shards.sh
---

## Goal

The selftest fixture gate must report a failed fixture command and only that.
Issue 1014: two shapes are silent and one is a false red.

## Scope

- `.agents/harness/selftest.sh:selftest_gate` — a failing redirect on a group or
  loop, right after an assignment, is a FAIL when the topic's earlier output
  has no trailing newline.
- `.agents/harness/selftest.sh:selftest_only_assigns` — a lone apostrophe in a
  heredoc body inside `$( )` opens no quote; a `case` pattern's `)` inside
  `$( )` closes no `$(`.
- `.agents/harness/selftest/selftest-shards.sh` — one case per shape.

## Assumptions

- A1: `printf partial; x="$(printf x)"; { echo a; } >"$TMP/missing/g"` with a topic output file gives no FAIL; with `printf 'partial\n'` it gives one — evidence: gate functions run alone, bash 5.2.21 (2026-12-24) — confidence: high
- A2: `A="$(cat <<X` / `it's` / `X` / `)" cp /no/a /no/b` gives no FAIL; with `its` it gives one — evidence: same run — confidence: high
- A3: `A=$(case x in x) false;; esac)` gives a FAIL — evidence: same run — confidence: high

## Out of scope

- A full bash parser. A shape this scanner still cannot read: say it in the
  comment above `selftest_gate`, do not chase it.
- The blind spots that comment already lists.

## Acceptance

- New cases in `selftest-shards.sh`, one per shape of A1–A3, each FAILS without
  the fix: the first two are a red run naming the command, the third a green run.
- The existing `st_scan` and `st_gate` cases pass.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed.

## Where to look

- `.agents/harness/selftest.sh:selftest_gate` — the `case "$last"` patterns.
- `.agents/harness/selftest.sh:selftest_only_assigns` — the quote stack.
- `.agents/harness/selftest/selftest-shards.sh:st_gate` — topic-level cases;
  `st_scan` — scanner cases. `st_gate` asserts a red run only: the green
  third case follows the `st-meant` block (`st_run`, rc 0).

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
- `printf-grep-q-sites` also edits `.agents/harness/selftest.sh` (topic list):
  reconcile.
