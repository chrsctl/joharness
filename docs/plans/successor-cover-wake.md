---
plan: successor-cover-wake
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
issue: 873
scope: .agents/docs/orchestrator-reference.md, shared:.agents/docs/orchestrated.md, shared:.claude/commands/keeper.md, shared:.agents/harness/selftest/orchestrated.sh
---

## Goal

A self-swap successor holds no `/orchestrator pass` wake during its first
turn, so a keeper wake inside it reads NOT LIVE and starts a second
orchestrator, or, where the spawn is refused, pages the human about a fleet
that is running. Maintainer's answer on issue 873 (option 1): give the
successor a wake before its first turn ends, with no change to what the
keeper checks.

## Scope

- `.agents/docs/orchestrator-reference.md` — § 0. Start: a session whose
  prompt carries `pass=` (a self-swap successor), right after step 3 has set
  its title and before step 4, arms one cover wake: `send_later`,
  `delay_minutes` 60, message = the `/orchestrator pass` wake of its own
  prompt (`harness=` line with `pass=1`, `Prior ledger` line, `ledger:`).
  Refused or erroring = report it, go on. § RETIRE step 5: replace "it holds
  no wake in that first turn ..." with the new behaviour. § Out-of-band arm:
  with several wakes pending, "the pending wake" is the one with the highest
  `pass=`.
- `.claude/commands/keeper.md` — the closing paragraph only: a retiring
  orchestrator's successor is no longer in the list of orchestrators that
  hold no wake in their first start (a human-started one still is). No step
  changes.
- `.agents/docs/orchestrated.md` — "Keeper liveness reads wakes" and
  "Self-swap, one turn": one sentence on the cover wake and why the successor
  arms it itself (it touches only itself; a session's calls on another were
  refused, #866).
- `.agents/harness/selftest/orchestrated.sh` — update the needle that pins
  the keeper.md paragraph; add one needle in § 0. Start for the cover wake.

## Assumptions

- A1: a cover wake at `pass=1` never runs beside the chain: the successor's
  first §4 arm writes `pass=2` or higher and the chain's numbers only rise,
  so the Superseded check drops the cover wake whenever a later wake is
  pending, a queued delivery included — evidence:
  `.claude/commands/orchestrator.md:Superseded` — confidence: medium (walk
  the cases: fired during the first turn, fired after it, after RUN END,
  after the next self-swap)
- A2: `send_later` works for the successor, because a self-swap runs only
  while `depth + 1 < limit` — evidence:
  `.agents/docs/orchestrator-reference.md:Lineage:` — confidence: high
- A3: the keeper already counts a pending `/orchestrator pass` wake, so no
  keeper step changes — evidence: `.claude/commands/keeper.md:Candidates:` —
  confidence: high

## Out of scope

- Any change to the keeper's steps or tools (no `list_sessions`).
- A predecessor-armed trigger bound to the successor: a call on another
  session.
- A human-started orchestrator's first turn: its duplicate exits at § 0.
  Start step 3, as written today.
- A first turn longer than 60 minutes.

## Acceptance

- `grep -c 'cover wake' .agents/docs/orchestrator-reference.md` — 1 or more.
- `grep -c 'holds no wake in that first turn' .agents/docs/orchestrator-reference.md` — `0`.
- The new selftest needle fails on the unchanged reference file and passes
  after the edit.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.

## Where to look

- `.agents/docs/orchestrator-reference.md:## RETIRE` — steps 2 and 5.
- `.agents/docs/orchestrator-reference.md:## Out-of-band arm` — pass
  numbering with a pending wake.
- `.claude/commands/orchestrator.md:RUN END.` — a retired title makes a late
  wake do nothing.
- `.agents/harness/selftest/orchestrated.sh:holds no wake in its first start`
  — the pinned sentence.

## Traps

- `.claude/commands/orchestrator.md` and `keeper.md` have byte bounds in
  `.agents/harness/selftest/reading-budget.sh`.
- `keeper-update-failed` also edits `keeper.md`, `orchestrated.md` and the
  selftest; `clerk-verdict-per-issue` also edits the selftest.
