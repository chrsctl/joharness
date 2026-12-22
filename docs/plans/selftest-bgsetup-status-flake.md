---
plan: selftest-bgsetup-status-flake
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
issue: none
scope: shared:.agents/harness/selftest.sh
---

## Goal

A selftest case in the runner, `status is running`, reads the background setup
status file right after `session-start` returns. It failed once inside a
`c2-run` fixture's no-change leg, so `c2-run: a case through a helper the
branch adds to the runner does not flip` read `FLIP 1` and `ci` was red on a
branch touching neither. Observed 2026-12-22 by `./joharness.sh ci`; a second
`ci` on the next head passed, and `selftest.sh` on `main` passed.

Seen again the same day, same row, in `c2-run: a new topic and no fix does not
flip`, by a local `./joharness.sh ci` on a mutated tree.

## Scope

- `.agents/harness/selftest.sh` — the `setup=background` block: the case waits,
  bounded, for the status it asserts instead of reading once.

## Assumptions

- A1: the read lands between the truncate and the write when
  `joharness.sh:cmd_setup_background` rewrites the status file with `>`, and
  reads empty — evidence: code reading only; not reproduced; the fixture showed
  `status is running PASS FAIL old` and no value — confidence: low

## Out of scope

- Skipping or removing the case.

## Acceptance

- `./joharness.sh ci` — `ci: pass`.
- With the status file emptied for 1s when the case first reads it, the case
  passes; before the change it fails.

## Where to look

- `.agents/harness/selftest.sh` — `expect "status is running"`.
- `joharness.sh:launch_background_setup`, `joharness.sh:cmd_setup_background` —
  every write of the status.
