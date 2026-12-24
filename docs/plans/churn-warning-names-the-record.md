---
plan: churn-warning-names-the-record
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
scope: shared:joharness.sh, shared:.agents/harness/selftest/ci-churn.sh
---

## Goal

The `== churn` warning tells a session to take the research step, and does not
say how to record it. The record is a `Churn-research:` commit trailer, named
only in the ceiling message and in `.agents/docs/agent-selection.md`. A session
that takes the step inside the warning band writes it elsewhere, the count does
not restart, and the orchestrator later kills it at `LOOP?`. Seen: issue 895's
manager, 2026-12-23. The step was written into the workstream file, commit
`0e4449ca` carries no trailer, the 10th rewrite (`159ab0c3`) reached the
ceiling, and the session was killed during its last verifier pass.

## Scope

- `joharness.sh:ci_churn` — the warning branch prints the trailer form too:
  `Churn-research: <path>: <requirement> vs <requirement>`, on the fix commit,
  and that the count for that file restarts there.
- `.agents/harness/selftest/ci-churn.sh` — one case on the warn band.

## Assumptions

- A1: only the ceiling branch of `ci_churn` names the trailer — evidence:
  `joharness.sh:ci_churn` — confidence: high
- A2: `LOOP?` in `dispatch` counts with `churn_top`, which applies the trailer
  there too — evidence: `joharness.sh:churn_top`, `apply` runs without `rec` —
  confidence: high

## Out of scope

- The thresholds, the ceiling, the trailer's rules, the orchestrator's KILL and
  LOOP steps.

## Acceptance

- New case in `ci-churn.sh`: the warn-band output (six commits, default
  ceiling) contains `Churn-research:`. It FAILS with the old `ci_churn`.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed.
- SHIPS: in a consumer after sync, on a branch with one file in 5 commits,
  `./joharness.sh ci` prints `Churn-research:` under `== churn`.

## Escape

- Entry: the research step, taken before the ceiling.
- Gate: `ci` stage `churn` warned and named no record; red comes only at the
  ceiling, which the session first reached with its last pushed commit.
- Route: this repo's gate, this plan.

## Where to look

- `joharness.sh:ci_churn` — both messages.
- `joharness.sh:run_check` — a green stage prints only on a matched phrase;
  `Fix undoing` is the warning's.

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
