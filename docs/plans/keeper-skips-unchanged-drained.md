---
plan: keeper-skips-unchanged-drained
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
serves: all
issue: none
scope: joharness.sh, .claude/commands/keeper.md, .claude/commands/orchestrator.md, .agents/docs/orchestrator-reference.md, .agents/docs/orchestrated.md, .agents/harness/selftest/orchestrated.sh
---

## Goal

"We constantly respawn orchestrators why?" With an empty queue the keeper still
starts an orchestrator every hour; each reads its rules, runs `dispatch`, finds
DRAINED and retires (gx 2027-01-01: one an hour from 13:47 to 19:47 UTC, none
spawned anything). The keeper starts none while nothing changed since the last
run that ended DRAINED. Any doubt starts one, as today.

## Scope

- `joharness.sh` — at a DRAINED run end, a record of what that run saw: the
  time and a digest of every origin head except the record's own branch. On
  the `fleet-stop` branch as one more record kind, or beside it: the build
  decides, and every present reader of `fleet-stop` keeps its answer.
- `.claude/commands/orchestrator.md`, `.agents/docs/orchestrator-reference.md`
  — RUN END writes the record at DRAINED only, never at PAUSED, DEFECT-BOUND, a
  human's stop or a duplicate's exit.
- `.claude/commands/keeper.md` — between NOT LIVE and the spawn: skip, with the
  one-line report `idle: unchanged since <UTC>`, when ALL hold:
  - the newest record is a drained one and its digest equals the heads now;
  - it is younger than 6 hours, so clocked roles (clerk, retro) still come due;
  - no open issue was updated after the record's time less one hour (the
    clerk's `JOHARNESS_ISSUE_CLERK_HOURS`);
  - the wake is the hourly one: a doorbell or a Routine run by hand always
    starts one.
- `.agents/docs/orchestrated.md` — Heartbeat: the cost line of a DRAINED fleet.
- `.agents/harness/selftest/orchestrated.sh` — the cases under Acceptance.

## Assumptions

- A1: the keeper is told to run git alone, never `joharness.sh`, because its checkout is old — evidence: `.claude/commands/keeper.md:your checkout is old` — confidence: high
- A2: no rule today looks at the queue before the keeper's spawn — evidence: `.claude/commands/keeper.md:NOT LIVE = this step, always` — confidence: high
- A3: a fired Routine's text says when it was run by hand — evidence: gx keeper wake 2027-01-01 20:01:21 UTC, "This task was run by hand, not at its scheduled time" — confidence: medium
- A4: the keeper session can read open issues (GitHub MCP or `gh api`) — evidence: none read; check before the build, and a failed read starts an orchestrator — confidence: low

## Out of scope

- The keeper running `dispatch`: it makes the cheap role carry the queue's rules.
- The heartbeat's cadence: the human's.
- Reading a doorbell's text: untrusted text would decide a spawn.

## Acceptance

- `./joharness.sh ci` — `ci: pass`, with new cases: the record is written at
  DRAINED and at no other end; a new branch, a moved `main` and a moved claim
  branch each change the digest; the record's own push does not; `fleet state`
  and `fleet hold` answer as before with a drained record newest.
- `./joharness.sh verify` — 0 failed.
- `keeper.md` names every failed read (record, heads, issues) as a start.

## Where to look

- `joharness.sh:fleet_append` — one record per commit, plain push.
- `joharness.sh:fleet_read` — the newest record that is not `notified` decides.
- `.claude/commands/keeper.md` — step 3.

## Traps

- An issue younger than the clerk's wait is read by nobody at the run that saw
  it, and no later push tells the keeper: hence the one-hour overlap.
- `orchestrator.md` sits at its byte bound (`reading-budget.sh`): move text out.
- A skip that is wrong stops the fleet silently; a start that is wrong costs
  one short session.
