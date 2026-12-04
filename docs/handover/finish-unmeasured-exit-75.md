---
workstream: finish-unmeasured-exit-75
status: in-progress
branch: claude/finish-unmeasured-exit-75-r1796396205
pr: none
plan: finish-unmeasured-exit-75
issue: none
session: https://claude.ai/code/session_01J1YMK5v5VfqT33fHwt1gnR
agent: opus
updated: 2026-12-04
next: Re-measure ci, verify, scratch-clone rc=75, fails-without-fix after round 2; then retire, PR, finish, merge
---

## Goal

A failed base fetch in `finish` must not end in `finish: pass`: exit 75,
`finish: UNMEASURED`, and step 7 says 75 = retry, never merge.

## Decisions

- A1: confirmed — `checks_gate` fetch failure left `fresh="as of the last fetch"` and measured on.
- A2: confirmed — `checks_level_end` failed-fetch branch `return 0`.
- A3: confirmed — `run_check` case: 0 pass, 3 skip, `*` fail.
- A4: confirmed — `git grep -nE 'joharness.sh"? finish|cmd_finish' -- .agents/scripts .agents/harness` hits only AGENTS.md prose; `.github/workflows/ci.yml:75` is a comment. No caller branches on finish's exit code.
- `ci` folds an UNMEASURED check into its FAIL (exit 1): run_check maps 75 for every caller, and ci's exit codes stay 0/1 (out of scope to change), so a 75 there must not read as a pass.
- An unmeasured start returns 75 after the refusals, BEFORE the suites (departs from the plan's "after the rest of the gate has run", verifier r13/r14; plan fixed on the branch; flagged in the PR body). A red the suites would find is then seen on the retry, which 75 demands; nothing merges on 75. An END fetch failure removes those this run wrote (tracked in `wrote[]`): they are written before `checks_level_end` so `checks_outrun` can read them.
- Fails without the fix (2026-12-04, plan's command, base `joharness.sh`): grep count 10; FAIL lines: "a failed base fetch is named UNMEASURED", "a failed base fetch ends finish UNMEASURED", "a failed base fetch is no finish pass", "a failed base fetch exits 75 (UNMEASURED) exit 0", "an unmeasured run writes no certificate and no green", "a failed END fetch leaves no certificate and no green", "and ends finish UNMEASURED", "and says retry, never merge" — 4657 passed, 8 failed.
- With the fix (2026-12-04, `.agents/harness/selftest.sh`): 4665 passed, 0 failed, 1 skipped. `./joharness.sh ci`: `ci: pass`; `./joharness.sh verify`: 6 passed, 0 failed. `wc -c < .agents/harness/AGENTS.md`: 7054.
- Scratch clone at cd3e7519 + retire commit (2026-12-04; pushed to a local bare origin, then `git remote set-url origin <missing path>`), `JOHARNESS_CHECKS=local ./joharness.sh finish; echo rc=$?`: `level        UNMEASURED: the fetch of origin/main failed` / `ci and verify NOT run: no fresh base to certify against. The last` / `green and certificate stand; retry finish, never merge on this run.` / `finish: UNMEASURED (checks (local)): a fetch failed; retry, never merge on this run` / `rc=75`. Same head: `ci: pass`, `verify` 6 passed 0 failed; fails-without-fix count 12, 4661 passed, 9 failed.
- After r12-r15 (2026-12-04): `./joharness.sh ci` → `ci: pass`; `./joharness.sh verify` → `6 passed, 0 failed`; fails-without-fix (plan's command) count 12, 4658 passed, 9 failed — the 8 above plus "an unmeasured start runs no suite".
- Built by the manager directly: four files, one coupled change; no disjoint split worth a worker.

## Rejected

## Review

- r1: (plan-checker) consumer-repos.md bound 27484 had 2 bytes free; a paragraph reds reading-budget (fixed: paragraph cut to 3 lines, past moved out — two `git show` citations, a GROUNDED note, the 172-commit aside; 27483 bytes)
- r2: (plan-checker) acceptance scratch-clone run and SHIPS lacked JOHARNESS_CHECKS=local; github mode never fetches (fixed: plan names local mode; selftest cases all run local)
- r3: (plan-checker) "origin URL a path that does not exist" ambiguous: never-existed = UNPUSHED red (fixed: plan says push first, then set-url; fixture does)
- r4: (plan-checker) step 7 "fails = unmeasured, retry" is the manager's own fetch rule, replacing it orphans it (fixed: kept, finish's 75 added beside it)
- r5: (plan-checker) run_check shared with ci: a 75 there would print ci: pass (fixed: cmd_ci folds UNMEASURED into FAIL, plan says so)
- r6: (plan-checker) certificate/green written before checks_level_end; end-only fetch failure leaves one; no case (fixed: removed on end 75, case 5 added)
- r7: (plan-checker) fails-without-fix grep depends on case names (fixed: plan requires UNMEASURED/unmeasured in names; cases carry it)
- r8: (plan-checker) AGENTS.md "today 6879" is 7018 (fixed: plan corrected; 7054 after the edit)
- r9: (plan-checker) acceptance items do not state failure shape; "four cases" is not a command (wontfix: expected output given, any other output is the failure; the selftest run is the command)
- r10: (plan-checker) Gas City exit-75 contract unverified in checkout (wontfix: motivation only; this repo's contract is the consumer-repos.md paragraph)
- r12: (verifier) case 2 passed for the wrong reason: with the start-fetch write guards removed the end-fetch removal still deleted the files, 0 failed (fixed: the guards are gone with r13's early return; case 2 now asserts no suite runs, the last green and certificate stand, and none is written when none stood)
- r13: (verifier) an UNMEASURED start ran the whole suite (local-check budget) for a run that can only end 75 or 1 (fixed in joharness.sh:checks_gate — return 75 after the refusals, before any suite; a refusal red still wins)
- r14: (verifier) an UNMEASURED start deleted the previous run's green and certificate, losing OUTRUN counts and the next CATCH-UP (fixed: same early return, before the deletions; selftest "an unmeasured start keeps the last green and certificate")
- r15: (verifier) consumer-repos.md dropped the WEAK and GROUNDED evidence grades to fit the budget (fixed: both restored; room from the `git show de9ca5eb` citation, past text; 27478 bytes)
- r16: (verifier) the ci fold of UNMEASURED into FAIL has no test (wontfix: no check ci runs returns 75, so no fixture can reach it without a test-only check; it keeps base behaviour, where 75 was already a FAIL)
- r17: review lines r12-r16 landed one commit after their fix f2ad6e28 (a failed scripted edit) (no change: history is not rewritten on a pushed branch)
- r18: (verifier) round 2: the early UNMEASURED return skipped the NO CHECK refusal, so a consumer with no local-check got "retry" instead of a red no retry changes (fixed in joharness.sh:checks_gate — NO CHECK checked before the 75; selftest "a failed fetch does not hide NO CHECK (unmeasured)")
- r19: (verifier) round 2: the scratch-clone quote in Decisions predates r13 and shows suites running (fixed: re-run at head, quote replaced)
- r20: (verifier) round 2: consumer-repos paragraph said "no suite" and named only checks_gate; an END fetch failure runs the suites (fixed: "at the start: no suite runs"; 27474 bytes)
- r21: (verifier) round 2: an END fetch 75 deletes a full green's still-true certificate, so the next lap is a full run, not CATCH-UP (wontfix: plan scope says no certificate on an UNMEASURED run; the end level is unmeasured, and a certificate for a head whose level no fetch confirmed is what this plan closes)
- r22: (verifier) round 2: new selftest cases did not pin HANDOVER_FETCH, red under an exported HANDOVER_FETCH=0 (fixed: every new case pins it; older cases unchanged, pre-existing, not this diff's)
- r23: `finish` red on `retire outcome` (merged mid-flight by plan retire-outcome-trailer): retire commit d9065fae on claude/finish-unmeasured-exit-75-1796386503 has no `Outcome:` trailer, and the stage judges every non-merge commit in base..HEAD, so no later commit clears it (fixed: the branch diff 059c15f1 re-applied to fresh origin/main on claude/finish-unmeasured-exit-75-r1796396205, retire commit carries `Outcome: shipped`; PR #840 closed pointing here; old branch kept)
- r11: (plan-checker) tree moved during plan check (no change: plan-checker reads the plan, the build was in a disjoint file set; the verifier gets a still tree)

## Blockers

None.

## Where to look

- `joharness.sh:cmd_finish` — verdict lines.
