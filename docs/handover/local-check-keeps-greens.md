---
workstream: local-check-keeps-greens
status: in-progress
branch: claude/local-check-keeps-greens
pr: none
plan: local-check-keeps-greens
issue: none
session: https://claude.ai/code/session_01J1YMK5BySwrYwuHcPDFyBP
agent: opus
updated: 2026-12-03
next: finish, open PR, merge
---

## Goal

A timed-out local-check with no red hands its green units to the next run on
the same head, so `finish` does not re-run suites that already passed.

## Decisions

- A1: confirmed — `joharness.sh:checks_local_check` exports `JOHARNESS_RETEST_PATHS`/`JOHARNESS_RETEST_FROM` on RETEST; `CHECKS_SCOPED=1` stops `checks_gate` certifying.
- A2: confirmed — `checks_local_check`: `[ "$rc" -eq 124 ] && [ "$el" -ge "$secs" ]` prints the timeout.
- Units channel = a file in the git dir (`JOHARNESS_LOCAL_CHECK_UNITS`, `green <unit>` / `red <unit>`), not log lines: a suite's own output cannot forge it.
- A run handed `JOHARNESS_RESUME_GREENS` is SCOPED by the harness, not by trust in the check: a skipped unit can never reach a certificate.
- A resumed run that times out again keeps the union of handed and new greens, or a third run re-runs the skipped ones.

## Rejected

- None yet.

## Review

- r1: (plan-checker) strict SAME-head hand-off never fires when the base moves during the run and the next finish needs a merge (wontfix: the plan's interface; follow-up plan `resume-greens-across-catch-up` in this PR)
- r2: (plan-checker) who marks a resumed green SCOPED was unchosen (fixed: the harness forces it; plan Scope says so)
- r3: (plan-checker) a resumed run timing out again: union or not, unstated (fixed: union, plan Scope)
- r4: (plan-checker) "written no red" and the green-report channel undefined (fixed: units file, plan Scope)
- r5: (plan-checker) base-swap acceptance not one runnable command (fixed: command and expected output in plan Acceptance)
- r6: (plan-checker) consumer-sync acceptance cannot run here and does not exercise finish (wontfix: boilerplate shared by every queued plan; PR body)
- r7: (plan-checker) acceptance names no failure shape (fixed: the swap command names what red looks like)
- r8: (plan-checker) Goal cited gx #2350/#2341 and a third run the report does not hold (fixed: Goal states only what the report backs)

- r9: (verifier) budget trims stripped evidence and WEAK markers from four consumer-repos.md passages, pointing at a bare `git log` (fixed: WEAK restored, each passage names the `git show <sha>` that recovers it; the budget guard itself untouched)
- r10: (verifier) the gx timeout quote carried no WEAK marker (fixed)
- r11: (verifier) 9 of 17 `resume:` cases pass on the base's joharness.sh (no change: they are guard cases the base passes because it hands nothing; a mutant dropping the head, red and consumption checks reds all 8 that matter, measured 2026-12-03; PR body names them)
- r12: (verifier) a resumed RETEST green also writes the retest-green carry file (no change: same as any scoped RETEST)

## Blockers

None.

## Where to look

- `joharness.sh:checks_local_check` — timeout branch and RETEST hand-off.
