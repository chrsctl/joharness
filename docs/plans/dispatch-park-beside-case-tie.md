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
it" fails at random (issue 997). Its two parks have one commit time, and
`clerk_park_early` reads the clock once per park: a minute rollover between
two reads makes the later one look older, so the line reads
`PARKED #32 ..., and #31 too` instead of `..., and #32 too`.

## Scope

- `.agents/harness/selftest/dispatch-park.sh` — make the `park-s` park (#32)
  younger than the two #31 parks: its `ckpark` hours argument `2` becomes `1`.
  One comment line says why: equal ages can reorder across a minute rollover.

## Assumptions

- A1: the clock is read per park — evidence: `joharness.sh:dispatch_defect_state` calls `now_s now`, and `joharness.sh:clerk_park_early` calls it once per parked branch and keeps the strictly greater age — confidence: high
- A2: that order flip is what fails the case — evidence: clerk run of the topic alone, 2026-12-23: unchanged `455 passed, 0 failed`; with `now_s` made to return 60 s more on each call, `454 passed, 1 failed`, the line reading `PARKED #32 unplanned 2h after its first park ..., and #31 too` — confidence: high
- A3: a park 1h old still counts — evidence: `joharness.sh:clerk_park_early` drops a park only when its age is under `JOHARNESS_DEFECT_CLERK_HOURS` (default 1) — confidence: high

## Out of scope

- `joharness.sh`: parks seconds apart in age may rank either way in real use; both are named on the line. Not this change.
- Retrying or loosening the `expect`.

## Acceptance

- `grep -c "ckpark park-s own-s 'defect: #32: the lint breaks' 1" .agents/harness/selftest/dispatch-park.sh` — `1`.
- With `now_s` in `joharness.sh` temporarily returning 60 s more on each call: the case passes with the change and FAILS without it. Restore `joharness.sh`; say both in `## Review`.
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
