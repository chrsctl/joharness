---
workstream: stop-and-limit-recovery
status: in-progress
branch: claude/stop-and-limit-recovery
pr: none
plan: stop-and-limit-recovery
issue: 897
session: https://claude.ai/code/session_01J1YMK75iDr5vvbqGBZop2x
agent: opus
updated: 2026-12-22
next: Retire, open the pull request, finish
---

## Goal

Issue 897, the parts needing no maintainer call: a manager stopped by a usage
limit resumes once it lifts, a successor leaves no second live orchestrator
title, an interrupted orchestrator re-arms.

## Decisions

- A1: confirmed — `grep throttled .claude/commands/orchestrator.md` prints
  nothing on the base; no health row reads the detail, so the first FAILED row
  (CRASHED) matches.
- A2: confirmed — `orchestrator-reference.md` § 0. Start step 3: LIVE needs
  RUNNING, PENDING or a pending pass wake; nothing retitles an idle one.
- Rule bodies live in the reference, `orchestrator.md` gets a row and a
  pointer: the file sits at its byte bound, and the bound stays.
- Research step (r17 undid r9, r19 undid r6). What § Throttled must satisfy:
  (1) never dead while it can be woken; (2) always reaches an exit; (3) one
  push per stuck head; (4) no push that states a falsehood; (5) state read only
  where a row opens the section; (6) a later block's push survives. Conflicts:
  (1) vs (2) = delivery decides, both branches spelled in the section; (3) vs
  (4) = the key ends on a head move alone, the text claims only what a second
  limit on that head makes true too. Re-arm: "a wake is armed" vs "a first
  start runs whole" = a cover wake, the form Pass entry already restarts from.
- Second research step (r24 vs r33 vs r37): three patches to one base defect,
  a double respawn off a stale `session:` line, each opened another case. It is
  no part of the Goal: put back to the base's text, filed as #942.
- Unmoved = head only: a nudge that fails on the limit moves `updated_at`.

## Rejected

- None yet.

## Review

- r1: (plan-checker) byte headroom stale, 1 byte left (fixed)
- r2: (plan-checker) the record-drop row shadows a throttled nudge; "unmoved" undefined (fixed)
- r3: (plan-checker) `notified=` reused, swallows a later block's push (fixed)
- r4: (plan-checker) re-arm ledger contradicts § Out-of-band arm (fixed)
- r5: (plan-checker) re-arm ignores `cover=yes` wakes (fixed)
- r6: (plan-checker) re-arm with no earlier wake, delay, harness=, retire= undefined (fixed)
- r7: (plan-checker) throttled against GONE and § Unclaimed, COMPLETED ambiguous (fixed)
- r8: (plan-checker) retitle order inside step 3 unstated (fixed)
- r9: (plan-checker) undeliverable nudge undefined (fixed)
- r10: (plan-checker) needle acceptance not runnable (fixed)
- r11: (plan-checker) no acceptance says what failure looks like (fixed)
- r12: (plan-checker) successor-cover-wake trap stale (fixed)
- r13: (plan-checker) other queued plans on shared files unnamed (no change: all paths are `shared:`, the cost is a reconcile)
- r14: (plan-checker) the retitle may be refused on another session, #866 (fixed: the plan and rule say so)
- r15: (verifier) re-arm ledger misses a respawn the cut pass made: double spawn, uncounted (fixed: created_at against the wake, counted; the stale `session:` read is the base's, #942)
- r16: (verifier) re-arm ignores a paused heartbeat (fixed)
- r17: (verifier) throttled with no transport is stuck for good (fixed: CRASHED rows decide)
- r18: (verifier) an older stall nudge fires a false throttled push (fixed: own ledger state, `+told`)
- r19: (verifier) a cut first start re-arms without § 0. Start (fixed: a cover wake)
- r20: (verifier) no `status_bucket` still respawns a throttle (fixed)
- r21: (verifier) GONE exempts only the FAILED clause (fixed)
- r22: (verifier) refused retitle: two instructions (fixed)
- r23: (verifier) byte headroom stale in this file (fixed)
- r24: (verifier) double respawn still open for a COMPLETED or idle old session (wontfix: pre-existing on the base, outside the Goal, #942)
- r25: (verifier) the `throttled=` drop is read by no row (fixed: no drop, the head ends it)
- r26: (verifier) that drop would push twice per head (fixed: same rule)
- r27: (verifier) undelivered nudge still pushes "after a nudge" (fixed)
- r28: (verifier) no bucket and no transport = no exit (fixed: steps spelled in § Throttled)
- r29: (verifier) respawn inference catches foreign and this turn's spawns (fixed: parent and window)
- r30: (verifier) the cut pass's role spawns are lost (fixed)
- r31: (verifier) fixes undid fixes with no research step (fixed: Decisions, Churn-research trailer on the fix commit)
- r32: merge resolution reworded the line #896's self-swap needle reads (fixed)
- r33: (verifier) the title read may pick a FOREIGN twin and leave ours unread (wontfix: the title read it patches is put back to the base, #942)
- r34: (verifier) the re-arm drops `throttled=` with the head unmoved (fixed)
- r35: (verifier) r27 and r30 have no test (fixed)
- r36: (verifier) one Churn-research trailer, recorded as several (fixed)
- r37: (verifier) skipping a FOREIGN manager respawns beside it (wontfix: same, the rule is taken back, #942)
- r38: (verifier) self-swap check sits under the wrong comment (fixed)
- r39: (verifier) byte count in the plan's Traps stale (no change: a dated reading, the plan retires here)
- r40: (verifier) one intermittent red of `c2-run: an old case skipping both ways is no unread`, outside the diff, 1 of 4 runs, output not kept (no change: plan selftest-bgsetup-status-flake, the same symptom on other no-flip cases; that it is the same cause is an inference)
- r41: (verifier) the foreign-manager rule blocks a dead one for good, misses REQUIRES_ACTION and the plain spawn (wontfix: rule taken back, all cases in #942)
- r42: (verifier) its needle pins the sentence only (no change: taken back with the rule)
- r43: (verifier) `ci` red once under load, unit `checks` timed out after 1800s, outside the diff (no change: plan checks-bounded-lost-stop)
- r44: (verifier) the spawn prompt named a commit range (no change: a re-pass needs its range)
- r45: (verifier) pass over 7dc9fbb6..f1de92e2: 9 findings (no change)
- r46: (verifier) pass over f1de92e2..74305980: 8 findings (no change)
- r47: (verifier) pass over ebcb6e3d..1e5442f2: 5 findings (no change)
- r48: (verifier) pass over 1e5442f2..2239ff7c: 4 findings (no change)
- r49: (verifier) pass over 2239ff7c..b70d37d0: 6 findings (no change)

## Blockers

None.

## Where to look

- `.claude/commands/orchestrator.md:CRASHED` — the health table.
