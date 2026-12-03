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

A local-check that times out keeps nothing: the next `finish` re-runs every suite that already passed. In chrsctl/gx #2350 two 5400 s runs each ended with 16 to 17 suites green and 0 red, then a third full run (~3 h of runs, ~8 h blocked); #2341 hit the same bound earlier. Let a timed-out run with no red hand its green suites to the next run on the same head, the way a RETEST hands paths. Report: #798, F6 and the unblock note. Full report: `git show 1162adc8:docs/research/manager-wall-time-off-the-diff.md`.

## Scope

- `joharness.sh` — `checks_local_check`: on rc 124 with the check having written no red, keep a file in the git dir (beside `checks_retest_file`) naming the head and the units the check reported green; the next run on the SAME head exports it to the check (a new variable, declared in the knob table). Any other head, or a red, discards it.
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
- Each new selftest case FAILS on the merge base's `joharness.sh` (swap it in, run `.agents/harness/selftest.sh`, name the red cases in the PR body).
- Consumer side: after the next harness sync into a consumer, that consumer's `./joharness.sh ci` prints `ci: pass`.

## Where to look

- `joharness.sh:checks_local_check` — the timeout branch and the RETEST hand-off.
- `joharness.sh:checks_retest_file` — where a hand-off file lives.
- `.agents/docs/consumer-repos.md:Local checks` — the check's contract.

## Traps

- Never relax a guard that just caught you: fix what made it misread (`.agents/docs/feedback.md`).
- A test for a fix must fail without it (Loop step 5).
- Never let a skipped unit count toward a certificate: that is a merge no full run saw.
