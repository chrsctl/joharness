---
workstream: orchestrator-self-swap
status: in-progress
branch: claude/866-self-retire
pr: none
plan: orchestrator-self-swap
issue: 866
session: https://claude.ai/code/session_01J1YMK45dg5SDEMYCBENghc
agent: opus
updated: 2026-12-06
next: ci, verify, finish, PR closing #866, merge
---

## Goal

#866: the keeper's cross-session calls are denied by the cloud classifier;
the orchestrator retires itself and starts its own successor.

## Decisions

- A1: confirmed — orchestrator.md ## Tools lists create_session, set_session_title, archive_session; RUN END retitles self.
- A2: confirmed — get_session on this session 2026-12-06: lineage depth 1, limit 8.
- A3: confirmed — reference § 0. Start step 3: a retired title is never LIVE whatever its wakes.
- A4: confirmed — grep on origin/main hits only the scope files; README.md said the keeper swaps (added to scope).
- Lineage: each self-swap deepens by one. Guard: swap only while
  `depth + 1 < limit`; else keep arming `retire=yes` in place and report
  `retire waits: lineage`, a fresh /orchestrator re-roots.
- Successor prompt is built in the retiring pass from the wake text §4
  would arm (the same text it writes into send_later, built from the wake
  it received), not read back from a stored wake: arming then reading back
  would leave a pending wake on the retired session for nothing.
- Self-retitle refused = spawn nothing (two LIVE is worse than a late swap).
- Doorbell `retire ready` removed: no keeper action depends on it now.
- A keeper wake inside the successor's first turn may start one more,
  which exits at Start step 3 as a duplicate: the existing human-start case.

## Rejected

- Keeper SWAP kept as fallback beside the self-swap: its retitle and create_session are the very calls #866 measured refused.

## Review

- r1: (plan-checker) spawn prompt carried repo and branch beside the plan path — verifier gets the documented fields only (fixed)
- r2: (plan-checker) acceptance grep -c counts FAIL lines too, no test name fixed — acceptance greps the exact PASS line (fixed)
- r3: (plan-checker) lineage guard undefined — plan Scope defines depth + 1 < limit and the in-place arm (fixed)
- r4: (plan-checker) successor prompt source ambiguous: stored wake vs this pass — Decisions, built from the wake text this pass would arm (fixed)
- r5: (plan-checker) self-retitle refusal, retry and stall trigger undefined — Scope steps 3-4 and the 2x bound notice (fixed)
- r6: (plan-checker) doorbell kept or removed unstated — removed, Scope says so (fixed)
- r7: (plan-checker) README Keeper paragraph goes stale — README in scope and edited (fixed)
- r8: (plan-checker) acceptance items lack failure shape — ci line names red (fixed)
- r9: (plan-checker) keeper fallback refusal and lineage cap left to a human with no Issue remainder (wontfix: #866 accepts the fallback may be refused; the lineage cap reports its own fix line)
- r10: (plan-checker) A3 anchor split across lines; an out-of-band wake may still be pending — anchor shortened; a retired title is never LIVE whatever its wakes (fixed)
- r11: (verifier) lineage cap leaves the chain in one session forever, keeper never re-roots it (wontfix: running in place keeps the fleet working where the keeper's create_session is refused; re-root routed to #867)
- r12: (verifier) steps 1, 3, 4 end the turn before Retire stalled is reached (fixed: intro says a turn-ending step runs Retire stalled first; needle)
- r13: (verifier) successor inherits retire-reported= and mutes its own stall notice (fixed: step 2 drops it; needle)
- r14: (verifier) joharness.sh conf line still says the keeper starts the successor (fixed: reworded, joharness.sh added to plan scope)
- r15: (verifier) workstream next: stale after the build commit (fixed)
- r16: (verifier) Acceptance names no consumer-side check for a SHIPS plan (fixed: keeper.md grep named as the consumer check)

## Blockers

None.

## Where to look

- `.agents/docs/orchestrator-reference.md:## RETIRE`
