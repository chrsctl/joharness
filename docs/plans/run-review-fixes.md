---
plan: run-review-fixes
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
serves: all
issue: none
scope: joharness.sh, .agents/harness/selftest/retire-outcome.sh, .agents/harness/selftest/dispatch-park.sh, .agents/docs/plans.md, .agents/docs/manager-reference.md, .agents/docs/orchestrated.md, .agents/docs/orchestrator-reference.md, .agents/harness/AGENTS.md, .claude/commands/orchestrator.md
---

## Goal

A review of the Dec 3-6 joharness changes against the gx runs of Dec 6-9
(requester, 2026-12-09: "are they needed? Can we improve?") found three
harness costs the runs paid: a plan retire pushed without its `Outcome:`
trailer forced a new branch (three managers, 2026-12-07); a red base's hold
kept the fix of a second, one-park red behind the first's fix while both
reds sat in one suite (#2635/#2636, 2026-12-09); and a human-ordered clerk
spawned with the bare `Run /clerk` declined itself (2026-12-09). Fix each.

## Scope

- `joharness.sh` — `lint_retire_outcome`: a later EMPTY commit on the
  branch's own line may carry the trailer; the failure prints the repair command.
  `cmd_dispatch`: under a hold, every parked issue's plan is a fix (replaces
  the transitive closure, which it subsumes).
- `.agents/harness/selftest/retire-outcome.sh`, `dispatch-park.sh` — cases.
- `.agents/docs/plans.md`, `manager-reference.md`, `.agents/harness/AGENTS.md` (Loop 7)
  — the repair commit.
- `.agents/docs/orchestrated.md` — the hold's fix rule.
- `.agents/docs/orchestrator-reference.md`, `.claude/commands/orchestrator.md`
  — a human-ordered role spawn carries the role lines.

## Assumptions

- A1: the three gx managers had no way back but a new branch — evidence: `lint_retire_outcome` judges each deleting commit's own trailer only; force-push is forbidden (AGENTS.md Loop 3) — confidence: high
- A2: #2636's fix was held behind #2635's — evidence: gx orchestrator session_01J1YMK6Bc9YrAaL8QfDZqpg dispatch output "HOLD — red base: #2635 (6 parked), its fix not retired" on go-goldens-tzdata-host — confidence: high
- A3: the bare prompt, not the first word, made the clerk decline — evidence: session_01J1YMK2wV1NpfZ27EyRYWL3 got `Run /clerk`, session_01J1YMK36J5knLkXb368K66h got `Run /clerk --ordered` + role lines and ran — confidence: medium

## Out of scope

- Lowering the hold's two-park threshold: one park may be a manager's own reading (orchestrated.md).
- Consumer drift (gx sync CI blocked by billing): routed as an issue.
- `finish` reading known reds: a consumer's local-check owns its suites.

## Acceptance

- `./joharness.sh ci` — `ci: pass`
- `./joharness.sh verify` — 0 failed
- SHIPS: after the sync, in chrsctl/gx: `./joharness.sh ci` — `ci: pass` (its retire outcome and dispatch stages run the shipped code)
