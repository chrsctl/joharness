---
workstream: resume-greens-across-catch-up
status: in-progress
branch: claude/resume-greens-across-catch-up
pr: none
plan: resume-greens-across-catch-up
issue: none
session: https://claude.ai/code/session_01J1YMK7ZFfiwUqkgbrRk29e
agent: opus
updated: 2026-12-03
next: Re-run ci, base measurement and kb=tip mutation for scenarios E-F; then retire and finish
---

## Goal

Kept greens from a timed-out local-check run survive a merge of the base that
CATCH-UP or RETEST would accept, so the hand-off fires when the base moves
during a long run.

## Decisions

- A1: confirmed — `checks_gate` writes the green file only under `rc -eq 0`; a timeout sets `rc=1` in `checks_local_check`, so `checks_outrun` prints NOT OUTRUN.
- Bound: the CATCH-UP refusals and `JOHARNESS_CATCHUP_COMMITS`, measured from the kept head and a new `base=` line (the tip the timed-out run pinned): no certificate exists after a timeout.
- RETEST shape hands new names (`JOHARNESS_RESUME_RETEST_GREENS`/`_PATHS`), never `JOHARNESS_RESUME_GREENS`: a check written to the same-head contract would skip units a changed path feeds. Fail-safe: an old check reads neither and runs everything.
- RETEST-shape units are not unioned into the next keep: the check may have had to re-run them and timed out first.

## Rejected

- None yet.

## Review

- r1: (plan-checker) spawn prompt carried branch and instructions beyond the path (no change: findings judged on the plan alone)
- r2: (plan-checker) no CATCH-UP bound exists after a timed-out run: no certificate, kept file has no base (fixed: plan defines base= and the bound from the kept head)
- r3: (plan-checker) "both variables" and "minus the units" ambiguous; harness cannot map paths to units (fixed: plan names the two new variables; the check decides)
- r4: (plan-checker) CATCH-UP shape: the gate never runs local-check under CATCH-UP (fixed: plan says this is the kept head's merge shape, local-check still runs)
- r5: (plan-checker) fail-on-base acceptance has no command and no case prefix (fixed: command and `resume across:` prefix)
- r6: (plan-checker) ci/verify acceptance lacks failure statement (fixed)
- r7: (plan-checker) Goal's decision unrecorded; doc bullet covers RETEST only (fixed: Goal states the decision, doc bullet covers both shapes)
- r8: (plan-checker) red-base-transitive-fix also shares joharness.sh, unnamed (no change: both shared:, disjoint functions)
- r9: (plan-checker) 90-minute run unsourced (fixed: cites gx 5400 s)
- r10: (plan-checker) round 2: fail-on-base grep counts each FAIL twice (fixed: cut at the FAIL-lines summary)
- r11: (plan-checker) guard cases pass on the base, so "every case fails" cannot hold (fixed: each scenario needs one failing assertion; guards allowed)
- r12: (plan-checker) which base= the kept file keeps when units are carried (fixed: the older one when it carried units)
- r13: (plan-checker) "pinned tip" could be tip or pin (fixed: names checks_gate's tip)
- r14: (plan-checker) KNOBS rows ambiguous and required by knobs-declared (fixed: own Scope bullet)
- r15: (plan-checker) acceptance items 3-4 lack failure statement (fixed)
- r16: (plan-checker) Goal cited r1 for the certificate-bound claim (fixed: cites checks_gate)

- r17: paired run: `bash .agents/harness/selftest.sh` in an origin/main 63abe976 worktree with this branch's checks.sh, 2026-12-03: 4550 passed, 9 failed, all 9 `resume across:` (A 4, B 2, C 2, D 1) (no change)
- r18: own ci caught checks_resume_shape run in $(): its globals lost, 5 resume across: reds (fixed: sets CHECKS_RESUME_SHAPE, called directly)
- r19: (verifier) a carried chain kept the oldest base, so "base has not moved" read moved: an own commit with no merge got the RETEST pair (fixed: kept file adds tip=, checks_resume_shape refuses when ref has not moved since it; scenario F)
- r20: (verifier) no test covers the oldest-base rule of r12; kb=tip mutation passes every case (fixed: scenario E, chain over the bound)
- r21: (verifier) plan said an own commit after the merge = unset; on a branch path it is the RETEST shape (fixed: plan reworded; same as from a certificate)
- r22: (verifier) consumer-repos.md 2 bytes under its reading budget; STARVED cut forced by it (no change: cut text was history, reachable via git show de9ca5eb)
- r23: (verifier) consumer-side acceptance unverified here: needs a consumer repo (no change: fixture evidence only; PR body says so)
- r24: paired runs 2026-12-03 on 38f15b67: `./joharness.sh ci` ci: pass; `bash .agents/harness/selftest.sh` on origin/main 63abe976 with this checks.sh: 4552 passed, 11 failed, all `resume across:` (A 4, B 2, C 2, D 1, E 1, F 1); same on this head with `kb="$tip"` (r12 mutated out): 4561 passed, 2 failed, both scenario E (no change)

## Blockers

None.

## Where to look

- `joharness.sh:checks_local_check` — the resume file and its head check.
- `joharness.sh:checks_catch_up` — the bound and the retest set.
