---
plan: docs-names-non-ascii
urgency: normal
agent: sonnet
effort: high
needs: quoted-docs-names, gate-output-escaped
requirement: none
serves: all
issue: 1053
scope: shared:joharness.sh, .agents/harness/handover-guard.sh, .agents/harness/queue-context.sh, .agents/harness/handover-context.sh, shared:.agents/harness/selftest/ci-graph-lint.sh, .agents/harness/selftest/release.sh, shared:.agents/harness/selftest/retro.sh, .agents/harness/selftest/handover-guard.sh, .agents/harness/selftest/queue-context.sh
---

## Goal

A non-ASCII or non-UTF-8 name under `docs/` must be read and printed
correctly by the `joharness.sh` readers that plan `quoted-docs-names` leaves
out (issue 1053).

## Scope

Byte rule for every item below: the shell and awk work runs under `LC_ALL=C`.
To keep bytes 0x80-0xFF in a `tr` set, `-` stays LAST
(`'A-Za-z0-9._/\200-\377-'`): `/-\200` reads as a range and breaks the set.

- `joharness.sh` release rows: `release_report`, the `release   :` rows in
  `cmd_dispatch`, and the `release   :` / `skip      :` lines of
  `release <branch>` and `release --human <branch>` — every workstream path
  keeps bytes 0x80-0xFF, turns any other character outside `A-Za-z0-9._/-`
  into `?`, then passes through `fast_lane_show`.
- `joharness.sh` plan stems compared or printed through
  `tr -cd 'A-Za-z0-9._-'` (claim rows, `release`, the claim-to-plan compares)
  — keep bytes 0x80-0xFF, so `plan: café` still names `docs/plans/café.md`.
  Find every such call with `grep -n "tr -cd 'A-Za-z0-9._-'"`; change the
  ones that hold a plan stem.
- `joharness.sh:conduct_candidates`, `joharness.sh:retro_candidates`,
  `joharness.sh:conduct_agents`, `joharness.sh:conduct_ranked` and
  `joharness.sh:retro_concerns` — each name pattern `[A-Za-z0-9._-]` also
  accepts bytes 0x80-0xFF. ASCII punctuation and spaces stay refused. Check
  that `conduct_rows` and `retro_logged` read such a stem back from a ledger
  row, else the candidate repeats for ever.
- `joharness.sh:lint_quoted_names` (added by `quoted-docs-names`) — also
  refuse a name that is not valid UTF-8, same red and warn rule, with its own
  wording (git does not quote such a name). Use the valid-sequence test
  `gate-output-escaped` added to `fast_lane_show`; do not write a second one.
- Name filters piping `grep -E` into `grep -vE`: `joharness.sh:cmd_upgrade`,
  `joharness.sh:retro_queue_block`, `.agents/harness/handover-guard.sh` — BOTH
  greps of each pair run under `LC_ALL=C`.
- The `show_safe` copies in `.agents/harness/queue-context.sh` and
  `.agents/harness/handover-context.sh` — replace a lone 0x80-0x9F byte the
  way `fast_lane_show` does after `gate-output-escaped`.
- The selftest files in `scope:` — the cases under Acceptance.

## Assumptions

- A1: with `core.quotePath=false`, `release` prints a stale claim
  `docs/handover/café.md` as `docs/handover/caf.md` — evidence: scratch clone,
  `joharness.sh` of origin/manage/quoted-docs-names, `./joharness.sh release`
  (2026-12-24). On origin/main bd2de33f the row is absent: git quotes the
  name — confidence: high
- A2: there, `release <branch>` prints a path holding U+202E raw — evidence:
  verifier scratch repo, same source (2026-12-24) — confidence: high
- A3: `grep -E '\.md$'` under `C.UTF-8` prints `binary file matches` and no
  line for a name holding byte 0xFF — evidence: that command (2026-12-24) —
  confidence: high
- A4: the retro readers skip a non-ASCII workstream name — evidence:
  `joharness.sh:conduct_candidates` pattern, read, not run — confidence: high
- A5: `lint_quoted_names` does not flag a non-UTF-8 name — evidence: the
  function on origin/manage/quoted-docs-names, read, not run — confidence: high
- A6: there, `dispatch` free rows are already escaped (by `queue-context.sh`)
  — evidence: verifier scratch repo (2026-12-24) — confidence: high

## Out of scope

- Quoted names (`"`, backslash, control characters): `quoted-docs-names`.
- `ci` graph lint output: plan `graph-lint-output-escaped`.
- `feedback` and `finish` paths: plan `gate-output-escaped`.
- The `tr -cd` calls on `pr:` and `session:` values.
- A printed `?` path that does not open: deliberate, such a name is renamed.

## Acceptance

- New selftest case: stale claim `docs/handover/café.md` with `plan: café` —
  `release` prints `docs/handover/café.md` and no `typo` line. FAILS without
  the fix.
- New selftest case: stale claim whose name holds U+202E — `release <branch>`
  prints no such bytes. FAILS without the fix.
- New selftest case: a retired `docs/handover/café.md` is a retro candidate,
  and is not one once the ledger names it. FAILS without the fix.
- New selftest case: a tracked `docs/handover/` name holding byte 0xFF — `ci`
  fails and names it. FAILS without the fix. Where the filesystem refuses the
  name, the case builds the index entry with `git update-index`.
- New selftest case: under `LC_ALL=C.UTF-8`, a branch whose own workstream
  name holds byte 0xFF — the guard's filter keeps the name. FAILS without the
  fix.
- New selftest case: a lone byte 0x9B in a plan file name — the queue hook
  prints `?`. FAILS without the fix.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. All four scripts ship: a consumer runs
  `./joharness.sh release` and sees the whole name.

## Where to look

- `joharness.sh:release_report` — the stripped path.
- `joharness.sh:conduct_candidates` — the path pattern and ledger read.
- `joharness.sh:retro_candidates` — the same pattern, twice.
- `joharness.sh:retro_concerns` — the ledger stem test.
- `joharness.sh:fast_lane_show` — the guard.
- `.agents/harness/handover-guard.sh:docs/handover` — the `grep -E` filter.

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
- Plans `quoted-docs-names`, `graph-lint-output-escaped` and
  `gate-output-escaped` also edit `joharness.sh`: a reconcile merge is
  expected.
