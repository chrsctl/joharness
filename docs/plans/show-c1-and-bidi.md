---
plan: show-c1-and-bidi
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: 1021
scope: shared:joharness.sh, shared:.agents/harness/selftest/retire-outcome.sh
---

## Goal

A file name from a branch must not reorder or control the terminal that
prints a check. Issue 1021: `fast_lane_show` replaces bytes 0x00-0x1F and
0x7F only, so UTF-8 C1 controls and bidi controls print raw.

## Scope

- `joharness.sh:fast_lane_show` — also replace, with `?`: U+0080-U+009F,
  U+061C, U+200E, U+200F, U+202A-U+202E, U+2066-U+2069. Match the UTF-8 bytes,
  in any locale. Every other character prints unchanged.
- `.agents/harness/selftest/retire-outcome.sh` — one case.

## Assumptions

- A1: those characters print raw — evidence: the function run on a name holding
  U+202E and U+009B, piped to `od -c`, shows both unchanged (2026-12-24) — confidence: high
- A2: every printed branch file name goes through this one function for the
  checks issue 1021 names — evidence: `grep -n fast_lane_show joharness.sh` — confidence: medium

## Out of scope

- Printing paths that do not go through `fast_lane_show` today.
- Zero-width and other format characters.

## Acceptance

- New selftest case: a workstream file name holding U+202E and U+009B, in a
  `retire outcome` red — the output holds neither byte sequence. FAILS without
  the fix.
- Same case: a name holding `café` prints `café`.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships to consumers.

## Where to look

- `joharness.sh:fast_lane_show` — the one guard.
- `joharness.sh:lint_retire_outcome` — a caller the case drives.

## Traps

- A test for a fix must FAIL without it.
- A UTF-8 continuation byte 0x80-0x9F is part of many letters and dashes:
  replace whole sequences, never single bytes.
- Other queued plans also edit `joharness.sh`: reconcile.
