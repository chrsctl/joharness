---
workstream: clerk-twin-by-issue
status: in-progress
branch: manager/clerk-twin-by-issue
pr: none
plan: clerk-twin-by-issue
issue: 907
session: https://claude.ai/code/session_01J1YMK458f8FRYiKNpS5sWQ
agent: opus
updated: 2026-12-23
next: Verifier re-pass over the fix commit, then retire, finish, pull request
---

## Goal

Two clerk passes with no shared issue must not stop each other: a pass claims
issue numbers, and loses only those another pass holds.

## Decisions

- A1: confirmed — `plans.md`, Numbered artefacts: every branch re-reads after each merge of the base.
- A2: confirmed — `cmd_curate --apply` skips only `claimed on` plans, writes derived scopes to a fixed point.
- A3: confirmed for the cadence (`clerk_landed`). Imprecise for `last read`: it is the oldest author time in the newest landed merge, less the knob, so the claim commit now dates it. That is nearer the real read, and errs early.
- A4: confirmed — `clerk_yield` returns unless exactly one row is in flight.
- A5: confirmed — `role_suppressed` takes any in-flight row.
- A6: confirmed — clerk.md §3, "One defect filed twice", is judgement; no command compares issues.
- Own row reading `yielded` counts as in flight in the twin check: the check now runs long after the last push, so a park meanwhile would STOP a pass holding its claim.
- The claim commit is pushed before the local ref moves, so a refused push leaves no claim.

- Research step on the claim push (r16, r18, r19 and round three all churned it). It must: retry after a refused push; pick up a push that landed unseen; never take another clone's claim; end whatever counts as its own. The pair in conflict was "make a new commit on retry" against "know my commit by its sha". Settled: ownership is the clone's, not a commit's. One lasting mark a clone (`Clerk-Pass:`) in every claim it makes, so any retry is a new commit and any that lands is known; the end commit sits on origin's tip.

## Rejected

- One recorded commit a branch, pushed by every retry: locked a refused pass to its first list, and outlived the branch.
- Adopting origin's claim by comparing numbers, parent or tree: another clone's looks the same.

## Review

- r1: (plan-checker) no guard on the branch --claim/--end push to (fixed: plan names the clerk-<digit> guard)
- r2: (plan-checker) second claim after a failed push undefined (fixed: pushed first, local ref after)
- r3: (plan-checker) a failed end leaves the claim, unclear exit (fixed: clerk.md runs --end on it)
- r4: (plan-checker) <other> undefined with several holders (fixed: base first, then the total order)
- r5: (plan-checker) claiming line shape and position (fixed: one line a number, after claimed)
- r6: (plan-checker) Acceptance lacks commands and failure looks (fixed: reworded)
- r7: (plan-checker) orchestrator-reference.md sentence becomes false (fixed: in scope, that sentence only)
- r8: (plan-checker) overlapping clerk-sweep-lists-retired not named (fixed: Traps)
- r9: (plan-checker) stale trap on clerk-verdict-per-issue (fixed: dropped)
- r10: (plan-checker) second --twin run also in clerk-unique-branch-name (fixed: Traps say it is built here)
- r11: (plan-checker) A3 imprecise on last read (no change: recorded under Decisions, errs early)

- r12: (verifier) a yielded clerk's claims are not listed, so the park-called clerk takes them too (fixed: listed, bar the parked issue; the twin check still passes over that row, as the plan says)
- r13: (verifier) the own-yielded-row block has no test (fixed: dispatch-park.sh case)
- r14: (verifier) an unreadable read is reported as TWIN: deferred and ended (fixed: clerk.md goes by the pushed line, one re-run first)
- r15: (verifier) a TWIN stop or a drop after the pull request opened has no rule (fixed: clerk.md closes it, or corrects its body)
- r16: (verifier) a claim push that landed but read as failed strands the local branch (fixed: the same claim again picks origin's up)
- r17: (verifier) --first-parent untested, its reason wrong (fixed: dropped)

- r18: (verifier) a second clone on the same branch name adopts the first's claim (fixed: the claim sha is recorded in the clone before the push, refs/joharness/claim/<branch>; claim, twin and end ask clerk_mine)
- r19: (verifier) --end after a repeated STOP ends another clone's pass, or a healthy own one (fixed: clerk_mine on --end; clerk.md sends `one claim a pass` to --twin)
- r20: (verifier) only the oldest parked issue of a yielded clerk is freed (fixed: CLERK_EARLY_ALL)
- r21: (verifier) `holds nothing` contradicts its listed claims (fixed: the line and orchestrated.md say what stays skipped)
- r22: (verifier) adoption guards untested (fixed: replaced by the recorded sha on top of HEAD, cases for both)

- r23: (verifier) two clones in one second make the same claim commit (fixed: Clerk-Pass: trailer)
- r24: (verifier) a retry overwrites the recorded sha and locks the pass out (fixed: the retry pushes the recorded commit)
- r25: (verifier) a pass counted as own could not be ended when its local branch strayed (fixed: the end commit sits on origin's tip; --twin names the claim to run again instead of GO)
- r26: (verifier) the yielded line names a list dispatch does not print (fixed: names ./joharness.sh clerk)
- r27: (verifier) a second --end on an unclaimed pass says another pass (fixed: ended already)
- r28: (verifier) an untested redundant condition, a stale comment, a wrong date (fixed: condition gone, both texts corrected)

- r29: (verifier) a refused push locks the pass to its first numbers (fixed: the mark is the clone's, a retry makes a new claim)
- r30: (verifier) a stale recorded claim is pushed for a reused branch name (fixed: nothing is recorded a branch)
- r31: (verifier) origin ahead of HEAD reads as a missing claim (fixed: its own reason and remedy)
- r32: (verifier) the yielded line contradicts itself (fixed: reworded)

- r33: (verifier) the yielded line claims the parked issue is still the yielded clerk's (fixed: the parked ones aside)
- r34: (verifier) --twin names a --claim that refuses once HEAD or origin moved on (fixed: only when origin's tip sits on HEAD, else merge)
- r35: (verifier) pass over 8b4be2b5..371fc018: 2 findings (no change)

- r36: merging clerk-unique-branch-name conflicted in clerk.md and left branches in the role fixture (fixed: both rule sets kept, --twin never once the pull request is open; the fixture clears every clerk ref)

## Blockers

None.

## Where to look

- `joharness.sh:role_twin_run`, `joharness.sh:clerk_twin_rows`, `joharness.sh:clerk_walk`.
