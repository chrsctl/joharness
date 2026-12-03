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

`local-check-keeps-greens` hands a timed-out run's green units only to the next run on the SAME head. A base that moves during a long run (gx: 5400 s, `consumer-repos.md` "Resuming a timed-out run") makes the next `finish` refuse BEHIND, so the manager merges `origin/main` in and the greens are discarded: the hand-off may never fire where it is needed most. Decided: yes, kept greens survive a merge of the base in the shape a CATCH-UP or RETEST from a certificate accepts, under the same `JOHARNESS_CATCHUP_COMMITS` bound, measured from the kept head and the tip the timed-out run pinned (a timed-out run writes no certificate, so the certificate's own bound never applies; plan-checker finding r1 on `local-check-keeps-greens`).

## Scope

- `joharness.sh` — the kept file gains `base=<pinned tip>` (`checks_keep_greens`). `checks_catch_up` gains a `resume <kept head> <kept base>` mode: the kept pair stands in for the certificate, HEAD as is, silent, same refusals and bound; it reports the paths the merge could have changed. `checks_local_check` (now also given `<ref> <tip>`) uses it when HEAD is not the kept head:
  - CATCH-UP shape (no such path): the greens are handed as `JOHARNESS_RESUME_GREENS`, as on the same head. This is the kept head's merge shape, not the gate's CATCH-UP from a certificate (none exists after a timeout), so local-check still runs.
  - RETEST shape: the harness cannot map paths to units, so the check decides: it gets `JOHARNESS_RESUME_RETEST_GREENS` and `JOHARNESS_RESUME_RETEST_PATHS`, new names so a check written for the same-head contract (which skips every handed unit) reads neither. These units are not carried into a later keep unless the check reports them green again.
  - Any other shape, the bound exceeded, or catch-up off: discarded, with one `RESUME: … dropped: <reason>` line.
  - The bound counts from the oldest base a carried green stands on.
- `.agents/docs/consumer-repos.md` § Local checks, "Resuming a timed-out run" — both shapes' contract; the two variables in the `joharness.sh` knob registry.
- `.agents/harness/selftest/checks.sh` — cases, prefix `resume across:`: timeout, base moves, clean merge with no shared path = greens handed, SCOPED, no certificate; a shared path = retest pair handed, `JOHARNESS_RESUME_GREENS` unset; over the bound, and an own commit after the merge = unset, with the dropped line.

## Assumptions

- A1: a timed-out run is red, so it writes no green file and `checks_outrun` reads NOT OUTRUN after it — evidence: `joharness.sh:checks_gate` (green file written on rc 0 only) — confidence: high

## Out of scope

- Any certificate from a resumed run.
- Mapping paths to units in the harness.

## Acceptance

- `./joharness.sh ci` prints `ci: pass`; anything else is red.
- `./joharness.sh verify` prints `0 failed`; any other count is red.
- Every `resume across:` case FAILS on the merge base's `joharness.sh`: in a worktree of `origin/main` with this branch's `checks.sh` copied in, `bash .agents/harness/selftest.sh 2>&1 | grep -c 'FAIL.*resume across:'` equals the number of `resume across:` cases; the PR body names them.
- `consumer-repos.md` names `JOHARNESS_RESUME_RETEST_PATHS` (`grep -c` ≥ 1).

## Where to look

- `joharness.sh:checks_local_check` — the resume file and its head check.
- `joharness.sh:checks_catch_up` — the bound and the retest set.

## Traps

- Never let a skipped unit count toward a certificate.
- A test for a fix must fail without it (Loop step 5).
