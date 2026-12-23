---
plan: dispatch-park-beside-case-tie
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
issue: 997
scope: shared:.agents/harness/selftest/dispatch-park.sh
---

## Goal

The `dispatch-park` selftest case "a park on another issue is named beside
it" failed once (issue 997; its output was not recorded). It can fail this
way: its three parks (`park-p` and `park-r` on #31, `park-s` on #32) have one
commit time, and `clerk_park_early` reads the clock once per park, so a minute
rollover between two reads makes the later one look older and the line reads
`PARKED #32 ..., and #31 too`.

## Scope

- `.agents/harness/selftest/dispatch-park.sh` — make the `park-s` park (#32)
  younger than the two #31 parks: its `ckpark` hours argument `2` becomes `1`.
  One comment line says why: equal ages can reorder across a minute rollover.

## Assumptions

- A1: the clock is read per park — evidence: `joharness.sh:dispatch_defect_state` calls `now_s now`, and `joharness.sh:clerk_park_early` calls it once per parked branch and keeps the strictly greater age — confidence: high
- A2: that order flip can fail the case (reproduced by injection; that it caused the one observed failure is inferred) — evidence: clerk run of the topic alone, 2026-12-23: unchanged `455 passed, 0 failed`; with `now_s` adding a GROWING offset (call n: n*60 s), `454 passed, 1 failed`, the line reading `PARKED #32 unplanned 2h after its first park ..., and #31 too`; with `park-s` at 1h the same clock gives `455 passed, 0 failed` — confidence: high for the reproduction, medium for the observed failure
- A3: a park 1h old still counts — evidence: `joharness.sh:clerk_park_early` keeps a park whose age is at least `JOHARNESS_DEFECT_CLERK_HOURS` (default 1); run in A2 with `park-s` at 1h — confidence: high

## Out of scope

- `joharness.sh`: parks seconds apart in age may rank either way in real use; both are named on the line. Not this change.
- Retrying or loosening the `expect`.

## Acceptance

- `grep -c "ckpark park-s own-s 'defect: #32: the lint breaks' 1" .agents/harness/selftest/dispatch-park.sh` — `1`.
- With `now_s` in `joharness.sh` temporarily adding a growing offset (a counter: call n adds n*60 s; a constant offset shows nothing), `JOHARNESS_SELFTEST=always ./joharness.sh ci` passes the case with the change and FAILS it without (other red under the skewed clock is expected, not this plan's). Restore `joharness.sh`; say both in `## Review`.
- `JOHARNESS_SELFTEST=always ./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.

## Where to look

- `.agents/harness/selftest/dispatch-park.sh:a park on another issue is named beside it` — the case and its parks.
- `joharness.sh:clerk_park_early` — how the oldest park is chosen.
- `joharness.sh:now_s` — the clock the temporary change replaces.

## Traps

- `dispatch-park-stale81-fixture` and `blocked-question-leftovers` also edit this file.
- Never skip or weaken the case to get green.
- Never commit the temporary `now_s` change.
