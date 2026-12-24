---
plan: gate-output-escaped
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: 1050
scope: shared:joharness.sh, shared:.agents/harness/selftest/checks.sh, shared:.agents/harness/selftest/feedback.sh, shared:.agents/harness/selftest/review.sh, shared:.agents/harness/selftest/fast-lane.sh
---

## Goal

Three readers still let bidi or C1 bytes through (issue 1050): local-mode
`finish` paths, `feedback` finding text and paths, and a lone C1 byte in
`fast_lane_show`.

## Scope

- `joharness.sh:checks_gate` — print the `UNCOMMITTED` path through
  `fast_lane_show`; the same for the first retest path printed by
  `joharness.sh:checks_catch_up` and `joharness.sh:checks_local_check`
  (`first ...`).
- `joharness.sh:fb_report_path` — print the finding text, the edge label and
  the path in both `== feedback:` headers through `fast_lane_show`. The tab
  between edge and text stays the split point.
- `joharness.sh:fast_lane_show` — also replace a byte 0x80-0x9F that is NOT
  part of a valid UTF-8 sequence. Bytes inside a valid sequence stay. Work
  byte by byte under `LC_ALL=C` (no `python`, no new dependency). Input that
  holds no byte 0x80-0x9F takes today's path, with no extra process.
- The selftest files in `scope:` — the cases under Acceptance: `checks.sh`
  (`finish`), `feedback.sh`, `review.sh`, `fast-lane.sh` (byte cases).

## Assumptions

- A1: `review` prints `agent: op<0x9B>31m` with the lone byte intact —
  evidence: scratch clone of origin/main bd2de33f, `./joharness.sh review`
  (2026-12-24) — confidence: high
- A2: `feedback joharness.sh` prints a merged finding holding U+202E raw —
  evidence: same clone — confidence: high
- A3: `checks_gate` prints `$f` with no filter — evidence:
  `joharness.sh:checks_gate`, read; the issue's run not repeated — confidence:
  high

## Out of scope

- `ci` graph lint output: plan `graph-lint-output-escaped`.
- `dispatch` and `release` rows, and the hooks' `show_safe` copy of the
  guard: plan `docs-names-non-ascii`.
- Removing printable non-ASCII text.

## Acceptance

- New selftest case: untracked file whose name holds U+202E, local-mode
  `finish` with every other condition met — the `UNCOMMITTED` line holds no
  such bytes. FAILS without the fix.
- New selftest case: a merged finding holding U+202E — `feedback <path>`
  prints `?` for it. FAILS without the fix.
- New selftest case: a lone byte 0x9B in `agent:` — `review` prints `?`.
  FAILS without the fix.
- New selftest case: `é`, `—`, `€` and `Û` (bytes C3 9B) in the same field
  print unchanged.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships: a consumer runs
  `./joharness.sh feedback <path>` and sees `?` for such bytes.

## Where to look

- `joharness.sh:checks_gate` — the `UNCOMMITTED` loop.
- `joharness.sh:fb_report_path` — the finding printout.
- `joharness.sh:fast_lane_show` — the guard and its comment.

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
- Plans `graph-lint-output-escaped`, `docs-names-non-ascii` and
  `quoted-docs-names` also edit `joharness.sh`: a reconcile merge is expected.
