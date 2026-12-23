---
plan: selftest-day-pinned
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
issue: 955
scope: shared:.agents/harness/selftest/role.sh, shared:.agents/harness/selftest/release-halt.sh
---

## Goal

`./joharness.sh ci` must not red because the run crossed UTC midnight.
`.agents/harness/selftest/role.sh` reads the day once (`role_today`); the
`joharness.sh` under test reads it again, later. Issue 955: 25 cases failed on
such a run and passed after midnight.

## Scope

- `.agents/harness/selftest/role.sh` — the script under test and the
  assertions read ONE day. Put a `date` wrapper first on `PATH` for this
  topic only (restore `PATH` at the topic's end): a format containing `%Y`
  is answered for ONE pinned day, the time of day still advancing (`-d
  @<pin day's midnight + now % 86400>` on the real `date`); every other call,
  `+%s` and a call that already passes `-d` included, goes to the real `date`
  unchanged. `role_today` is derived from the same pin. A frozen instant
  would freeze `%H%M%S` in clerk branch names, whose order a case relies on.
- `.agents/harness/selftest/release-halt.sh` — same treatment for `htoday`:
  `joharness.sh release` writes its own `date -u +%Y-%m-%d`, and two cases
  compare it with `htoday`. `hnow` there dates fixture commits that
  `dispatch` ages against the real clock: it stays on the real `date` (read it
  before the wrapper goes on `PATH`).

## Assumptions

- A1: `role_today` is set once and compared with days the script reads later — evidence: `.agents/harness/selftest/role.sh:role_today`, `joharness.sh` `date -u +%Y-%m-%d` — confidence: high
- A2: `release-halt.sh` has the same shape — evidence: `grep -n 'htoday' .agents/harness/selftest/release-halt.sh` — confidence: medium (read, never seen red)
- A3: pinning the printed day breaks no age computed from `+%s` or from commit times — evidence: none run — confidence: low; refuted = record the case and pin the day another way, never loosen an assertion

## Out of scope

- A new knob or environment variable in `joharness.sh` that fakes the date.
- Loosening an assertion to a date pattern.

## Acceptance

- With the pin set by hand to a day other than the real one, every case of
  both topics passes (try three days back and three ahead); with the wrapper
  removed and that day kept, the dated `GO` cases of `role.sh` and the two
  `htoday` cases of `release-halt.sh` (`next: Halted by a human`, the commit
  subject) FAIL. Put both outputs' counts in the pull request body.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.
- A consumer's check: `./joharness.sh ci` in a synced consumer is `ci: pass`.

## Escape

Entry, Gate, Route: answer in the pull request body
(`.agents/docs/plans.md`, Shape).

## Where to look

- `.agents/harness/selftest/role.sh:role_run` — how the script under test is run.
- `.agents/harness/selftest/release-halt.sh:htoday` — the second reader.
- `.agents/harness/selftest.sh:selftest_units` — topics share a shell per unit; a changed `PATH` must not leak.

## Traps

- Never skip or weaken a test to get green.
- `docs/plans/release-done-pipe.md` edits `release.sh`, not `release-halt.sh`: keep it that way.
