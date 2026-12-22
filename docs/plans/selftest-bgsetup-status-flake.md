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

## Scope

- `.agents/harness/selftest.sh` — the `setup=background` block: the case waits,
  bounded, for the status it asserts instead of reading once.

## Assumptions

- A1: the cause is the status file not yet written under load — evidence: the
  fixture's `status is running PASS FAIL old` row only; not reproduced —
  confidence: low

## Out of scope

- Skipping or removing the case.

## Acceptance

- `./joharness.sh ci` — `ci: pass`.
- With the stub's status write delayed by 2s, the case passes; before the
  change it fails.
- SHIPS: in a consumer, after sync, the selftest runner carries the bounded wait.

## Where to look

- `.agents/harness/selftest.sh` — `expect "status is running"`.
- `joharness.sh` — where the background setup writes its status.
