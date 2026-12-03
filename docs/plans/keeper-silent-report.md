---
plan: keeper-silent-report
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: none
scope: shared:.claude/commands/orchestrator.md, shared:.agents/docs/orchestrator-reference.md, shared:.agents/harness/selftest/orchestrated.sh
---

## Goal

When the keeper stops, nothing swaps the orchestrator, and nothing says so. In chrsctl/gx on 2026-12-03 the orchestrator's wakes carried `pass=350 retire=yes` against `JOHARNESS_ORCHESTRATOR_PASSES=6`, each answered "needed no action", its context at 393k; the keeper session was last updated 2026-11-22. `orchestrated.md` says "Without an up-to-date heartbeat nothing swaps" but no line reports it. The orchestrator reports a dead heartbeat to the human once, when its pass count passes a stated multiple of the bound. Report: #798, F7. Full report: `git show 1162adc8:docs/research/manager-wall-time-off-the-diff.md`.

## Scope

- `.claude/commands/orchestrator.md` — at the wake that arms `retire=yes` for the Nth time past the bound (N stated, e.g. pass ≥ 2 × `JOHARNESS_ORCHESTRATOR_PASSES`), report once to the human: heartbeat silent, the keeper session's id and `updated_at`, and the command to re-register it. Record `keeper-reported=<pass>` in the ledger so it reports once.
- `.agents/docs/orchestrator-reference.md` — the report's exact wording.
- `.agents/harness/selftest/orchestrated.sh` — a spelling case for the new rule, as the file does for its siblings.

## Assumptions

- A1: the pass number and `retire=yes` live only in the orchestrator's own wake prompt — evidence: `.claude/commands/orchestrator.md` (`pass=<this pass's number plus one> [retire=yes]`) — confidence: high
- A2: `orchestrated.md` states that nothing swaps without a heartbeat — evidence: `.agents/docs/orchestrated.md` (`Without an up-to-date heartbeat nothing swaps`) — confidence: high

## Out of scope

- The orchestrator spawning a keeper or a successor itself. Only the keeper spawns orchestrators (`orchestrated.md`, Roles).
- Any `joharness.sh` change: the count is the session's.

## Acceptance

- A new spelling case in `.agents/harness/selftest/orchestrated.sh` pins the added sentence, and fails on the merge base (name it in the PR body).
- `./joharness.sh ci` — `ci: pass`.
- `grep -n "keeper-reported=" .claude/commands/orchestrator.md` — one hit.
- Consumer side: after the next harness sync into a consumer, that consumer's `./joharness.sh ci` prints `ci: pass`.

## Where to look

- `.claude/commands/orchestrator.md:retire=yes` — where the wake is armed.
- `.claude/commands/keeper.md:retire=yes` — the side that should have answered.
- `.agents/docs/orchestrated.md:Without an up-to-date heartbeat nothing swaps` — the stated gap.

## Traps

- One role per session: the orchestrator reports; it does not do the keeper's work.
