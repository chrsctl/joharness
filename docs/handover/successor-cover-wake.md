---
workstream: successor-cover-wake
status: in-progress
branch: claude/successor-cover-wake
pr: none
plan: successor-cover-wake
issue: 873
session: https://claude.ai/code/session_01J1YMK4xxrUTRNKWWkREoMg
agent: opus
updated: 2026-12-22
next: Retire, open the PR, finish, merge
---

## Goal

A self-swap successor arms its own cover wake in its first turn, so a keeper
wake inside that turn reads it LIVE (issue 873, option 1).

## Decisions

- A1: refuted as planned — 2026-12-22, `list_triggers` `recurring` false with
  `enabled` unset listed 4 pending wakes and no fired one; adding
  `include_completed` true listed fired ones (`enabled` false, `ended_reason`
  `run_once_fired`), newest `created_at` first. Plan fixed: the fired read
  passes `include_completed` true and pages until the session's own cover wake.
- A2: confirmed — `orchestrator-reference.md` § RETIRE step 1.
- A3: confirmed — `keeper.md` step 2, Candidates: prompt prefix, exact title.
- One cover wake per successor: the restart a cover wake runs arms none, else
  a successor that keeps dying reads LIVE for ever.

- A1, queued case: a probe wake fired 00:40:28Z while this session's turn was
  still running is listed with `include_completed` true, `enabled` false.
- The cover wake carries the prompt's `ledger:` line, against the plan's "No
  ledger": a restart takes its ledger from its wake, and an empty one would
  push notices again and lose `respawns=`.
- Cover's four outcomes, one rule each (review churn, r10, r14, r17): chain
  armed = stop; wakes unreadable = report, stop; died, heartbeat paused or
  unread = push, stop; died = restart. No pair conflicts; "stop" is defined once, so a
  wording change to one outcome cannot drop it.

## Rejected

- Reading every page of fired wakes: one-shots are account-wide and pages end
  early on size; the own cover wake bounds the read.

## Review

- r1: (plan-checker) exemption named two sections only, `stop-and-limit-recovery` reads a pending wake too (fixed: § 0. Start exempts every rule but four, trap names the plan)
- r2: (plan-checker) ledger of the restarted run is ambiguous (fixed: the cover wake carries it)
- r3: (plan-checker) fired read ending without the own cover wake is undefined (fixed: do nothing)
- r4: (plan-checker) A1's queued case unmeasured (fixed: probe wake, Decisions)
- r5: (plan-checker) acceptance grep passes without the arm (fixed: greps the arm inside § 0. Start)
- r6: (plan-checker) other plans sharing the files unnamed (fixed: trap points at their scope lines)
- r7: (plan-checker) FROZEN rule's "a pass holds no wake" goes false (fixed: exception added)
- r8: (plan-checker) byte room unstated (no change: both files fit their bounds, reading-budget.sh untouched)
- r9: old needle pinned the Pass entry order without Cover (fixed: needle updated)
- r10: (verifier) cover wake restarts a fleet the human paused or stopped in the first turn (fixed: heartbeat `paused` = do nothing, needle added)
- r11: (verifier) the restarted start holds no wake and no shipped doc says so (fixed: orchestrated.md, The cover wake)
- r12: (verifier) FROZEN fence can race a queued cover wake (no change: Cover reads the triggers first, then § 0. Start step 3 re-reads the own title and stops on a retired one; the retitle is the fence's next call)
- r13: (verifier) arm printed after the rebuild it must precede; ungrammatical sentence (fixed: moved, order check added; reworded)
- r14: (verifier) re-pass over r10 to r13: a heartbeat the platform stopped reads `paused` too, so Cover stays silent on a dead fleet (fixed: it pushes `not restarted: heartbeat paused`, needle changed)
- r15: (verifier) re-pass prompt named the fix commit and the merge beyond the allowed fields (no change: no rationale leaked, the verifier judged the diff without them)
- r16: (verifier) unwrapped lines in the edit (fixed: rewrapped, whole bullet rewritten under r17)
- r17: (verifier) r14's fix dropped "do nothing" from the paused outcome, so the pass could run on (fixed: bullet rewritten from its requirements, Decisions; needles cover each outcome)
- r18: (verifier) orchestrated.md says no field tells a platform stop from a veto (fixed: reworded)
- r19: (verifier) an unreadable read stops silently (fixed: reports `cover unread`; no push, since a chain may be alive and the keeper still wakes)
- r20: (verifier) r16 claimed a rewrap that left a 123-character line; plan clause does not parse (fixed: both rewritten)
- r21: (verifier) pass over c71cde06..01a0931d: 4 findings (no change)
- r22: (verifier) pass over 01a0931d..fad4a0dd: 3 findings (no change)
- r23: (verifier) pass over fad4a0dd..930228a9: 5 findings (no change)
- r24: (verifier) a failed heartbeat read is not `paused`, so a literal reader restarts over a possible veto (fixed: any failed read stops, needle changed)
- r25: (verifier) orchestrated.md omits the unread outcome (fixed: added)
- r26: (verifier) plan clause wrapped mid-line (no change: the plan file retires with this branch)
- r27: (verifier) pass over 930228a9..f12533ca: 3 findings (no change)
- r28: (verifier) unread heartbeat stops silently, and the doc's reason (a chain may be alive) is false there (fixed: merged with `paused`, one outcome that pushes; doc states both reasons)
- r29: (verifier) "the heartbeat's read" could mean the keeper's `get_session` (fixed: names `list_triggers`)
- r30: (verifier) long lines again (fixed: rewrapped, longest line of both passages measured under 81)
- r31: (verifier) pass over f12533ca..6bc5227a: 3 findings (no change)
- r32: (verifier) a partial page of the heartbeat read could hide a paused one (no change: `list_triggers` `recurring` true returned the account's 2 Routines, `has_more` false, 2026-12-22)
- r33: (verifier) one push text covers paused and unread (no change: both ask the human to look at the heartbeat, and the session's report carries the error)
- r34: (verifier) pass over 6bc5227a..e9e0e35c: 2 findings (no change)

## Blockers

None.

## Where to look

- `docs/plans/successor-cover-wake.md` — the plan.
