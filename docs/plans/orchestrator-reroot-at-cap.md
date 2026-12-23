---
plan: orchestrator-reroot-at-cap
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: 867
scope: docs/adr/, .agents/docs/orchestrator-reference.md, .claude/commands/orchestrator.md, .agents/harness/selftest/orchestrated.sh, shared:.agents/docs/orchestrated.md
---

## Goal

An orchestrator at the lineage cap (`depth + 1 >= limit`) never retires: on
2026-12-23 joharness sat at pass 16 and gx at pass 84, limit 6. The maintainer
replaced #867's option 1 (run in place, notify) that day: hand over through
the keeper, and never let a refused keeper spawn stop the fleet.

## Scope

- `.agents/docs/orchestrator-reference.md` — § RETIRE step 1 sends the cap to
  a new § REROOT: fallback wake, retitle, ring the keeper; what the fallback
  wake does; where the successor finds the ledger.
- `.claude/commands/orchestrator.md` — Pass entry's Retired, the first-start
  ledger and the ledger grammar point there.
- `.agents/docs/orchestrated.md` — "Lineage, bounded" says why.
- `docs/adr/0001-the-keeper-starts-the-next-orchestrator-at-the-lineage-cap.md` — the decision, kept.
- `.agents/harness/selftest/orchestrated.sh` — pins each clause.

## Assumptions

- A1: a retired title is never LIVE, whatever wake it holds — evidence: .claude/commands/keeper.md:titled exactly — confidence: high
- A2: a doorbell makes the keeper run its LIVE check — evidence: .claude/commands/keeper.md:doorbell — confidence: high
- A3: the keeper's `create_session` may be refused on gx — evidence: .agents/docs/orchestrated.md:#866 — confidence: medium

## Out of scope

- `keeper.md`: its rules already start one when none is LIVE.
- Raising or reading around the platform's lineage limit.
- Restarting the two live orchestrators.

## Acceptance

- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed.
- The new selftest needles fail against `origin/main`'s three documents.

## Where to look

- `.agents/docs/orchestrator-reference.md:## RETIRE` — the self-swap this extends.

## Traps

- `orchestrator.md` is at its reading budget: raise no bound, trim instead.
- No commit under a core path.
