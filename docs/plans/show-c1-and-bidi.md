---
plan: show-c1-and-bidi
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: 1021
scope: shared:joharness.sh, shared:.agents/harness/selftest/retire-outcome.sh, shared:.agents/harness/selftest/fast-lane.sh
---

## Goal

A branch file name that `fast_lane_show` guards, or that `fast lane`, the
finding lints or `review` print as a workstream file, must not reorder or control the terminal. Issue 1021:
`fast_lane_show` replaces bytes 0x00-0x1F and 0x7F only, so UTF-8 C1 controls
and bidi controls print raw.

## Scope

- `joharness.sh:fast_lane_show` — also replace, with `?`: U+0080-U+009F,
  U+061C, U+200E, U+200F, U+202A-U+202E, U+2066-U+2069. Match the UTF-8 bytes,
  in any locale. Every other character prints unchanged.
- `joharness.sh:lint_fast_lane` — print the claim file names (`$fast`) through
  the same guard.
- `joharness.sh:lint_finding_ids`, `joharness.sh:lint_finding_markers`,
  `joharness.sh:lint_finding_routes`, `joharness.sh:review_report` — print each
  workstream file name through the same guard. Reads keep the raw name.
- `.agents/harness/selftest/retire-outcome.sh` — one case.
- `.agents/harness/selftest/fast-lane.sh` — one case.

## Assumptions

- A1: those characters print raw — evidence: the function run on a name holding
  U+202E and U+009B, piped to `od -c`, shows both unchanged (2026-12-24) — confidence: high
- A2: `lint_fast_lane` prints `$fast` without the guard — evidence:
  `joharness.sh:lint_fast_lane`, the `nfast`/`paste` lines and the prints after them — confidence: high

## Out of scope

- Names the session and handover hooks print.
- Zero-width and other format characters.

## Acceptance

- New `retire outcome` case: the branch deletes a PLAN file whose name holds
  U+202E, U+009B and `café` (a workstream name is never printed there) — the
  output holds neither byte sequence, and holds `café`. FAILS without the fix.
- New `fast lane` case: a `plan: fast` workstream file with such a name — that
  section's output holds neither byte sequence. FAILS without the fix.
- Same fixture: `finding ids` and `review` output hold neither byte sequence.
  FAILS without the fix.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships to consumers.

## Where to look

- `joharness.sh:fast_lane_show` — the one guard.
- `joharness.sh:lint_retire_outcome` — a caller the case drives.

## Traps

- A test for a fix must FAIL without it.
- Build fixture names from byte escapes (`$'\342\200\256'`, `$'\302\233'`):
  `$'\u202e'` writes literal text in a POSIX locale, and the case passes unfixed.
- A UTF-8 continuation byte 0x80-0x9F is part of many letters and dashes:
  replace whole sequences, never single bytes.
- `finding-lints-stacked-quoted`, `finding-lints-three-holes` and other queued
  plans also edit `joharness.sh`: reconcile.
