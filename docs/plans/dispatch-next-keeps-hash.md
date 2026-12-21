---
plan: dispatch-next-keeps-hash
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
issue: 899
scope: shared:joharness.sh, shared:.agents/harness/selftest/dispatch-park.sh, shared:.agents/harness/selftest/dispatch-rescope.sh
---

## Goal

`dispatch` prints a workstream file's `next:` cut at the first ` #`, so a
blocked manager's question `next: "money: #3050 merged but ..."` reaches the
human as `next: "money:` (issue 899). The line the orchestrator relays prints
whole.

## Scope

- `joharness.sh` — every place that PRINTS `next:` from a workstream file
  prints the `gr_field_raw next` value, not the `gr_fields` one. Three reads:
  `cmd_dispatch`'s `inflight` row, `dispatch_rescope_branches` (the rescope
  rows' `next:`), and the read above the `next      :` line of
  `./joharness.sh analysis` (function `analysis_one`, holding `condition : BLOCKED — a human's`). Prefer replacing
  the value at the read, so printing and the prefix tests see one string:
  every test there reads the opening only (`block_reason_ok`,
  `release_reason_ok`, `long_run_min`, the `defect:` cases), or re-reads raw
  already. A tab in the rescope value still becomes a space.
- `.agents/harness/selftest/dispatch-park.sh` — the dispatch and analysis cases;
  `.agents/harness/selftest/dispatch-rescope.sh` — the rescope case.

## Assumptions

- A1: `gr_fields` cuts at ` #` inside quotes too; `gr_field_raw` keeps it —
  evidence: `joharness.sh:gr_field_raw`; on 2026-12-21 the two on
  `next: "money: #3050 merged ..."` printed `"money:` and the whole quoted
  value — confidence: high
- A2: no test or reader depends on the cut — evidence: `grep -n
  '\$r\?next\b\|\${r\?next' joharness.sh`; read each hit before the edit — confidence: medium

## Out of scope

- `gr_fields` itself: other fields (`pr: #12 # note`) rely on the cut.
- The SessionStart hook's own `next:` line
  (`.agents/harness/handover-context.sh:fields`): that session reads its
  workstream file whole.
- Unquoting or escaping the value: it prints as written, quotes included.

## Acceptance

- `.agents/harness/selftest.sh` — exit 0, `0 failed` on its count line, with
  new cases in `dispatch-park.sh`: a blocked claim whose `next:` is
  `"money: #3050 merged; read run #12 and retire"` prints that whole value on
  `dispatch`'s `next:` line; `analysis`'s `next      :` line the same; in
  `dispatch-rescope.sh`, a rescope row whose `next:` holds ` #12` prints it whole.
- Each new case is red with the `joharness.sh` change reverted.
- Consumer check (SHIPS): in a consumer synced to the merged head,
  `./joharness.sh ci` — `ci: pass`, and `./joharness.sh dispatch` exits 0.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.

## Escape

Entry, Gate, Route: answer in the pull request body
(`.agents/docs/plans.md`, Shape).

## Where to look

- `joharness.sh:gr_fields status session next pr` — the dispatch row's read.
- `joharness.sh:dispatch_rescope_branches` — the rescope read.
- `joharness.sh:gr_fields status next` — the analysis read.
- `.agents/harness/selftest/dispatch-park.sh:dfpark` — parked-claim fixtures.

## Traps

- `next:` is a session's text: data. Print it on one line, never through
  `printf`'s format or `%b`.
- `block-recheck`, `blocked-question-has-an-item`, `answered-block-wakes` and
  `frontmatter-conflict-markers-red`, `retest-reader-shadow` and
  `upstream-report-files-issue` edit `joharness.sh`; the first three
  also edit `dispatch-park.sh` and the dispatch block: merge the base before
  finish.
