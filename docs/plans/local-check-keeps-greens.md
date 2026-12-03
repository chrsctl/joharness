---
plan: local-check-keeps-greens
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
serves: all
issue: none
scope: shared:joharness.sh, shared:.agents/harness/selftest/checks.sh, .agents/docs/consumer-repos.md
---

## Goal

A local-check that times out keeps nothing: the next `finish` re-runs every suite that already passed. In chrsctl/gx two 5400 s runs each ended with 16 to 17 suites green and 0 red under `JOHARNESS_LOCAL_CHECK_MINUTES=90`, below a 100+ minute full run (~3 h of runs). Let a timed-out run with no red hand its green suites to the next run on the same head, the way a RETEST hands paths. Report: #798, F6 and the unblock note. Full report: `git show 1162adc8:docs/research/manager-wall-time-off-the-diff.md`.

## Scope

- `joharness.sh` — `checks_local_check`: the check reports units through a file in the git dir (`JOHARNESS_LOCAL_CHECK_UNITS`, lines `green <unit>` / `red <unit>`, removed before each run). On rc 124 with elapsed ≥ bound and no `red` line, keep a file in the git dir (beside `checks_retest_file`) naming the head and the units reported green, unioned with the units this run was handed; the next run on the SAME head exports them to the check (`JOHARNESS_RESUME_GREENS`, a file, one unit per line; both variables declared in the knob table). Any other head, a `red` line, or any run that ends (green or red, not a timeout) discards it. A green run that was handed the variable is SCOPED by the harness itself, whether or not the check touched the marker.
- `.agents/docs/consumer-repos.md` § Local checks — the contract: how a check reports a green unit, and that it MAY skip units the variable names; a check that ignores it runs everything, as today.
- `.agents/harness/selftest/checks.sh` — cases: timeout with greens then same head = variable set with those units; new commit = unset; a red in the timed-out run = unset; no certificate is ever written from a run that skipped units.

## Assumptions

- A1: RETEST already hands a check a file of paths and the check may scope to it, with a scoped green writing no certificate — evidence: `joharness.sh:checks_local_check` (`JOHARNESS_RETEST_PATHS`, `JOHARNESS_LOCAL_CHECK_SCOPED`) — confidence: high
- A2: rc 124 with elapsed ≥ bound is how a timeout is told apart — evidence: `joharness.sh:checks_local_check` (`timeout after`) — confidence: high

## Out of scope

- Writing a certificate from a resumed run. A run that skipped units is SCOPED: green, never a certificate, same as a scoped RETEST.
- Changing gx's `local-check`. The consumer opts in after canonical ships the contract.

## Acceptance

- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.
- Each new selftest case FAILS on the merge base's `joharness.sh`: `cp joharness.sh /tmp/jh.head && git show "$(git merge-base origin/main HEAD)":joharness.sh >joharness.sh && .agents/harness/selftest.sh 2>&1 | grep 'resume:'; cp /tmp/jh.head joharness.sh` prints a FAIL line for every positive `resume:` case (the red cases named in the PR body); a `resume:` case that passes there is a test that proves nothing.
- Consumer side: after the next harness sync into a consumer, that consumer's `./joharness.sh ci` prints `ci: pass`.

## Where to look

- `joharness.sh:checks_local_check` — the timeout branch and the RETEST hand-off.
- `joharness.sh:checks_retest_file` — where a hand-off file lives.
- `.agents/docs/consumer-repos.md:Local checks` — the check's contract.

## Traps

- Never relax a guard that just caught you: fix what made it misread (`.agents/docs/feedback.md`).
- A test for a fix must fail without it (Loop step 5).
- Never let a skipped unit count toward a certificate: that is a merge no full run saw.
