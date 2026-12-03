---
plan: resume-greens-across-catch-up
urgency: normal
agent: opus
effort: high
needs: local-check-keeps-greens
requirement: none
serves: all
issue: none
scope: shared:joharness.sh, shared:.agents/harness/selftest/checks.sh, .agents/docs/consumer-repos.md
---

## Goal

`local-check-keeps-greens` hands a timed-out run's green units only to the next run on the SAME head. A base that moves during a 90-minute run makes the next `finish` refuse BEHIND, so the manager merges `origin/main` in and the greens are discarded: the hand-off may never fire where it is needed most. Decide whether, and under which bound, kept greens survive a merge of the base that a CATCH-UP or RETEST would accept (plan-checker finding r1 on `local-check-keeps-greens`).

## Scope

- `joharness.sh` — `checks_local_check` / `checks_catch_up`: when HEAD is the kept head merged with the base inside the CATCH-UP bound, keep the greens (CATCH-UP shape) or keep them minus the units a retest path could feed (RETEST shape: the check decides, so hand both variables); any other shape discards, as today.
- `.agents/docs/consumer-repos.md` § Local checks — the contract for a resumed RETEST.
- `.agents/harness/selftest/checks.sh` — cases: timeout, base moves, clean merge in reach = greens handed; over the bound = unset; a run handed greens never certifies.

## Assumptions

- A1: a timed-out run is red, so it writes no green file and `checks_outrun` reads NOT OUTRUN after it — evidence: `joharness.sh:checks_gate` (green file written on rc 0 only) — confidence: high

## Out of scope

- Any certificate from a resumed run.

## Acceptance

- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.
- Each new selftest case FAILS on the merge base's `joharness.sh` (as in `local-check-keeps-greens`'s Acceptance; name the red cases in the PR body).

## Where to look

- `joharness.sh:checks_local_check` — the resume file and its head check.
- `joharness.sh:checks_catch_up` — the bound and the retest set.

## Traps

- Never let a skipped unit count toward a certificate.
- A test for a fix must fail without it (Loop step 5).
