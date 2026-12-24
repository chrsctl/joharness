---
plan: docs-names-non-ascii
urgency: normal
agent: sonnet
effort: high
needs: quoted-docs-names
requirement: none
serves: all
issue: 1053
scope: shared:joharness.sh, .agents/harness/handover-guard.sh, shared:.agents/harness/selftest/ci-graph-lint.sh, .agents/harness/selftest.sh, shared:.agents/harness/selftest/analysis.sh, .agents/harness/selftest/handover-guard.sh, .agents/harness/selftest/dispatch-branch-plans.sh
---

## Goal

A non-ASCII or non-UTF-8 name under `docs/` must be read and printed
correctly by the `joharness.sh` readers that plan `quoted-docs-names` leaves
out (issue 1053).

## Scope

- `joharness.sh` release rows (`release_report` and the `release   :` rows in
  `cmd_dispatch`) — the `tr -cd 'A-Za-z0-9._/-'` on the workstream PATH drops
  non-ASCII bytes. Keep bytes 0x80-0xFF, turn any other character outside
  that ASCII set into `?`, then pass the result through `fast_lane_show`.
- `joharness.sh:conduct_candidates`, `joharness.sh:retro_candidates` and the
  agent-tier read after them — the path patterns `[A-Za-z0-9._-]` also accept
  bytes 0x80-0xFF. ASCII punctuation and spaces stay refused. Check that
  `conduct_rows` and `retro_logged` read such a stem back from a ledger row,
  else the candidate repeats for ever.
- `joharness.sh:lint_quoted_names` (added by `quoted-docs-names`) — also
  refuse a name that is not valid UTF-8, same red and warn rule.
- `joharness.sh` and `.agents/harness/handover-guard.sh` — the
  `grep -E '^docs/handover/...'` name filters run under `LC_ALL=C`.
- `joharness.sh:cmd_dispatch` — every row that prints a file name from
  `docs/` (free items first) prints it through `fast_lane_show`.
- The selftest files in `scope:` — the cases under Acceptance.

## Assumptions

- A1: with `core.quotePath=false`, `release` prints a stale claim
  `docs/handover/café.md` as `docs/handover/caf.md` — evidence: scratch clone,
  `joharness.sh` of origin/manage/quoted-docs-names, `./joharness.sh release`
  (2026-12-24). On origin/main bd2de33f the row is absent: git quotes the
  name — confidence: high
- A2: `dispatch` prints a free plan named `p<U+202E>.md` raw — evidence: same
  clone — confidence: high
- A3: `grep -E '\.md$'` under `C.UTF-8` prints `binary file matches` and no
  line for a name holding byte 0xFF — evidence: that command (2026-12-24) —
  confidence: high
- A4: the retro readers skip a non-ASCII workstream name — evidence:
  `joharness.sh:conduct_candidates` pattern, read, not run — confidence: high
- A5: `lint_quoted_names` does not flag a non-UTF-8 name — evidence: the
  function on origin/manage/quoted-docs-names, read, not run — confidence: high

## Out of scope

- Quoted names (`"`, backslash, control characters): `quoted-docs-names`.
- `ci` graph lint output: plan `graph-lint-output-escaped`.
- `feedback`, `finish` paths and lone C1 bytes: plan `gate-output-escaped`.
- The `tr -cd` calls on frontmatter values (`plan:`, `pr:`, `session:`).

## Acceptance

- New selftest case: stale claim `docs/handover/café.md` — `release` prints
  `docs/handover/café.md`. FAILS without the fix.
- New selftest case: a retired `docs/handover/café.md` is a retro candidate,
  and is not one once the ledger names it. FAILS without the fix.
- New selftest case: a tracked `docs/handover/` name holding byte 0xFF — `ci`
  fails and names it. FAILS without the fix. Where the filesystem refuses the
  name, the case builds the index entry with `git update-index`.
- New selftest case: a free plan whose name holds U+202E — `dispatch` output
  holds no such bytes. FAILS without the fix.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. Both scripts ship: a consumer runs
  `./joharness.sh release` and sees the whole name.

## Where to look

- `joharness.sh:release_report` — the stripped path.
- `joharness.sh:conduct_candidates` — the path pattern and ledger read.
- `joharness.sh:retro_candidates` — the same pattern, twice.
- `joharness.sh:fast_lane_show` — the guard.
- `.agents/harness/handover-guard.sh:docs/handover` — the `grep -E` filter.

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
- Plans `quoted-docs-names`, `graph-lint-output-escaped` and
  `gate-output-escaped` also edit `joharness.sh`: a reconcile merge is
  expected.
