---
plan: stop-and-limit-recovery
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
issue: 897
scope: shared:.claude/commands/orchestrator.md, shared:.agents/docs/orchestrator-reference.md, shared:.agents/docs/orchestrated.md, shared:.agents/harness/selftest/orchestrated.sh, shared:.agents/harness/selftest/reading-budget.sh
---

## Goal

Issue 897, the parts that need no maintainer call: a manager stopped by a
usage limit is picked up once the limit lifts, a successor leaves no second
live orchestrator title, and an interrupted orchestrator re-arms.

## Scope

- `.agents/docs/orchestrator-reference.md` § Control plane fields and
  `.claude/commands/orchestrator.md` §2 — a not-RUNNING manager whose
  `status_bucket` is FAILED with a usage or rate-limit `status_detail`: a
  row ahead of CRASHED: NUDGE once ("continue"), ledger `nudged`; never
  CRASHED or archived for that detail alone. Still unmoved on the next pass
  with the same detail = still throttled: report, keep it.
- `.agents/docs/orchestrator-reference.md` § 0. Start step 3 — after taking
  the title, `set_session_title` every OTHER not-archived session titled
  `🎼 orchestrator: <owner/repo>` that is not LIVE to the retired title,
  before the first `dispatch`. Refused = report it, go on.
- `.claude/commands/orchestrator.md` — a turn a human typed that ends with
  no pending `/orchestrator pass` wake for this session, and no human stop,
  arms one (ref § Out-of-band arm).
- `.agents/docs/orchestrated.md` — record the three rules.
- `.agents/harness/selftest/orchestrated.sh` — a needle per rule.

## Assumptions

- A1: "throttled, never dead" has no matching health row, so a throttled
  FAILED manager reads CRASHED — evidence:
  `.agents/docs/orchestrator-reference.md:throttled, never dead` —
  confidence: medium
- A2: an idle orchestrator with no pending wake is not LIVE and keeps its
  title — evidence: `.agents/docs/orchestrator-reference.md:A LIVE orchestrator` — confidence: high

## Issue remainder

- Stop: whether a human's bare Stop of the orchestrator means the fleet
  continues (the keeper messages it, then a successor) or stays stopped.
  Asked on issue 897.

## Out of scope

- Any change to `.claude/commands/keeper.md`.
- Arming a wake at the start of a pass: the recurring heartbeat already
  starts a successor after a pass that armed none.

## Acceptance

- The three new selftest needles fail on the unchanged files and pass after
  the edit.
- `grep -c 'throttled' .claude/commands/orchestrator.md` — 1 or more.
- Consumer check (SHIPS): in a consumer synced to the merged head,
  `./joharness.sh ci` — `ci: pass`, and `grep -c 'throttled'
  .claude/commands/orchestrator.md` — 1 or more.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.

## Where to look

- `.claude/commands/orchestrator.md:CRASHED` — the health table.
- `.agents/docs/orchestrator-reference.md:## 0. Start` — step 3.
- `.agents/docs/orchestrator-reference.md:## Out-of-band arm`.

## Traps

- Byte bounds (`.agents/harness/selftest/reading-budget.sh`): trim to fit.
- `successor-cover-wake` edits § 0. Start and Pass entry;
  `answered-block-wakes` and `blocked-question-has-an-item` edit the health
  table.
