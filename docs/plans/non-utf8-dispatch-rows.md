---
plan: non-utf8-dispatch-rows
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: none
scope: shared:joharness.sh, shared:.agents/harness/selftest/dispatch-park.sh
---

## Goal

`dispatch` and `release` must keep the rows of a plan whose name is not valid
UTF-8 under a UTF-8 locale. `ci` refuses new such names; one the merge base
already holds only warns, so it reaches these readers.

## Scope

- `joharness.sh:cmd_dispatch` — every `sed`, `grep` and `awk` reading queue or
  handover hook output runs under `LC_ALL=C`.
- `joharness.sh:release_report` — the `queue` row `grep -qE`, the same.
- `.agents/harness/selftest/dispatch-park.sh` — the case under Acceptance.

## Assumptions

- A1: a `dispatch` under `LC_ALL=C.UTF-8` drops the in-flight and `release   :`
  rows of a plan named with byte 0xFF, and `LC_ALL=C` prints them — evidence:
  verifier scratch repo on manage/docs-names-non-ascii fbcdf47f (2026-12-24),
  not re-run — confidence: medium

## Out of scope

- Readers already under `LC_ALL=C` (plan `docs-names-non-ascii`).

## Acceptance

- New selftest case: a branch claiming `docs/plans/z<0xFF>y.md`, blocked, with
  a newer `needs:` edge — `LC_ALL=C.UTF-8 ./joharness.sh dispatch` prints its
  `release   :` row. FAILS without the fix.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships: a consumer runs
  `./joharness.sh dispatch` and sees the row.

## Where to look

- `joharness.sh:cmd_dispatch` — the `rows=` and `ws=` readers.
- `joharness.sh:release_report` — the queue row filter.

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
