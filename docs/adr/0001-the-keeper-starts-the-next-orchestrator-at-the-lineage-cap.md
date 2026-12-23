# ADR 0001 — The keeper starts the next orchestrator at the lineage cap

**Status:** Accepted
**Date:** 2026-12-23
**Plan:** `docs/plans/orchestrator-reroot-at-cap.md` — recover it with `git log -p --diff-filter=D -- docs/plans/orchestrator-reroot-at-cap.md`
**Supersedes:** the answer on #867 of 2026-12-06 (option 1: keep running in place and only notify).

## Context

An orchestrator retires after `JOHARNESS_ORCHESTRATOR_PASSES` passes (6) by
starting its own successor, one lineage level deeper each time (#866). The
platform refuses `create_session` at level 8. On 2026-12-23 both live
orchestrators reported `retire waits: lineage 7/8`: `chrsctl/joharness` at
pass 16, `chrsctl/gx` at pass 84. Neither could retire, and every pass re-reads
the passes before it.

The maintainer ordered the permanent fix that day, replacing option 1.

## Decision

1. **At the lineage cap (`depth + 1 >= limit`) the orchestrator retires and the
   keeper starts the next one**, at the keeper's own depth plus one.
2. **The old orchestrator arms a fallback wake before it steps down.** No
   orchestrator live at that wake, and the heartbeat not paused = it takes its
   title back, runs on in place and notifies once. The keeper's spawn may be
   refused (#866, `chrsctl/gx`, 2026-12-06), and the fleet must not stop on
   that. The building session chose this part, not the maintainer.

Not chosen: measuring the keeper's spawn first. The fallback wake measures it
at every hand-over.

## Consequences

- A refused keeper spawn costs one pass interval, not the fleet.
- With no healthy heartbeat, or after one failed try, the orchestrator still
  runs on in place and says so.
- Rules: `.agents/docs/orchestrator-reference.md` § REROOT.
- Reversal trigger: the platform drops the lineage limit, or keeper spawns
  are refused as a rule, so that every hand-over falls back.
