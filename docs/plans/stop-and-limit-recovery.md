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

- `.claude/commands/orchestrator.md` §2, a THROTTLED row pointing to a new
  `.agents/docs/orchestrator-reference.md` § Throttled — a CLAIMED manager,
  IDLE or PENDING, bucket FAILED, a usage or rate-limit `status_detail`, its
  row not `blocked`. The row sits above the unratified and record-drop rows (a
  failed nudge moves `updated_at`, which would drop the record). NUDGE on
  every pass it still reads so, never CRASHED, archived or respawned for that
  detail. Unmoved = the head alone. Nudged on an earlier pass and head unmoved
  = one `PushNotification`, ledger `throttled=<head>` (never `notified=`: that
  would swallow a later block's push). Not delivered = the CRASHED rows
  decide: nothing else can wake it. ARCHIVED, COMPLETED or not found = the
  existing gone rows. An UNCLAIMED one stays § Unclaimed spawn rows'.
- `.agents/docs/orchestrator-reference.md` § 0. Start step 3 — after the
  title, the cover wake and the `@new` rebuild, `set_session_title` every
  OTHER session titled `🎼 orchestrator: <owner/repo>` that is not LIVE and is
  `IDLE` or `COMPLETED` to the retired title, before the first `dispatch`.
  Never one `RUNNING` or `PENDING` (the FROZEN fence owns those, interrupt
  first). Refused = report it, go on: where a classifier refuses calls on
  another session (#866) the old title stays, reported.
- `.agents/docs/orchestrator-reference.md` § Out-of-band arm, pointed to from
  `orchestrator.md` §4 — a turn in which a human TYPED text that is not a
  stop, that ran no pass to its end, and that leaves no pending `/orchestrator
  pass` wake for this session (`cover=yes` never counted), arms one, ONLY when
  this session's title is exactly the live one, no other session is LIVE and
  the run did not end (RUN END or a human's stop, its retitle refused).
  `pass=` = one above the highest among this session's wakes, fired ones
  included; ledger = that wake's stored ledger plus this turn's spawns; none
  exists = a `cover=yes` wake, which runs the first start again whole. A
  paused or unread heartbeat arms nothing. `retire=yes` carries over. The
  ended run keeps today's bullet (a ledger holding only the spawn). A bare
  Stop with nothing typed arms nothing: that is the open question below.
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
- Arming a wake at the start of a pass: the recurring heartbeat starts a
  successor after a pass that armed none. Where the keeper cannot spawn
  (`.agents/docs/orchestrated.md`, Self-swap) a human restarts it either way,
  and a wake armed early fails under the same usage limit.
- Nudging every FAILED manager after a gap: a FAILED turn for any other
  detail already reads CRASHED and is respawned.

## Acceptance

- `./joharness.sh verify` after the edit — 0 failed; with the three edited
  documents put back to `origin/main` and the selftest kept, every new check
  (throttled row, title retire, typed-turn arm) prints `FAIL`. A new check
  that passes there tests nothing.
- `grep -c 'throttled' .claude/commands/orchestrator.md` — 1 or more (0 before
  the edit).
- Consumer check (SHIPS): in a consumer synced to the merged head,
  `./joharness.sh ci` — `ci: pass`, and `grep -c 'throttled'
  .claude/commands/orchestrator.md` — 1 or more.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.

## Where to look

- `.claude/commands/orchestrator.md:CRASHED` — the health table.
- `.agents/docs/orchestrator-reference.md:## 0. Start` — step 3.
- `.agents/docs/orchestrator-reference.md:## Out-of-band arm`.

## Traps

- Byte bounds (`.agents/harness/selftest/reading-budget.sh`): `wc -c` on
  2026-12-22, `orchestrator.md` 23627 of a passing 23628. Trim first; raise a
  bound only with the reason in its comment.
- The cover wake (`cover=yes`) is landed in § 0. Start and Pass entry: every
  rule reading this session's wakes skips it;
  `answered-block-wakes` and `blocked-question-has-an-item` edit the health
  table and orchestrator docs.
