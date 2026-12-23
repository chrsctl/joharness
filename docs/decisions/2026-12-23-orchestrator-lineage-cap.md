# At the lineage cap, the keeper starts the next orchestrator

- **Date:** 2026-12-23
- **Decided by:** the maintainer
- **Issue:** #867
- **Replaces:** #867's answer of 2026-12-06, option 1: keep running in place
  and only notify

## Decision

An orchestrator that cannot start its own successor, because the platform's
lineage limit is reached (`depth + 1 >= limit`), retires and hands over through
the keeper. The keeper starts the next one at its own depth plus one.

## Why

An orchestrator retires after `JOHARNESS_ORCHESTRATOR_PASSES` passes (6) by
starting its successor, one level deeper each time. The limit is 8. On
2026-12-23 both live orchestrators reported `retire waits: lineage 7/8`:
`chrsctl/joharness` at pass 16, `chrsctl/gx` at pass 84. Neither could retire,
and every pass re-reads the passes before it.

## How the known risk is met

The keeper's spawn may be refused (#866, `chrsctl/gx`, 2026-12-06), which would
stop the fleet. So the old orchestrator arms a fallback wake before it steps
down. No orchestrator live when it fires, and the heartbeat not paused = it
takes its title back, runs on in place and notifies once. This part was chosen
by the session that built it, not by the maintainer.

## Not chosen

- Keep running in place and only notify: the state this replaces.
- Measure the keeper's spawn first, then decide: the fallback wake measures it
  at every hand-over.

Rules: `.agents/docs/orchestrator-reference.md` § REROOT.
