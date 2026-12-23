---
plan: one-respawn-per-branch
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
issue: 942
scope: shared:.claude/commands/orchestrator.md, shared:.agents/docs/orchestrator-reference.md, shared:.agents/harness/selftest/orchestrated.sh, shared:.agents/harness/selftest/reading-budget.sh
---

## Goal

The health pass must never put a second manager onto a branch that already has
a live successor. `.claude/commands/orchestrator.md` §2 reads a manager by its
branch's `session:` URL first. A respawned manager that has not pushed yet
leaves that URL naming its predecessor, so the next pass can match
`gone: RESPAWN on the branch` again.

## Scope

- `.claude/commands/orchestrator.md` §2 — which session is judged for a branch.
  One design that holds all four of:
  1. our successor is found before its first push;
  2. a FOREIGN manager with the same title is never nudged, archived or judged
     as ours, and never hides ours;
  3. nothing is spawned beside a live session on the stem: a FOREIGN one in
     `REQUIRES_ACTION` counts as live, and the plain spawn in § Unclaimed
     spawn rows counts as a spawn;
  4. a dead FOREIGN session never blocks the stem for good, and one that
     claimed the branch itself can still be respawned.
- `.claude/commands/orchestrator.md` §2 — the IDLE/PENDING
  `nudged, unchanged = gone` row: the old session does not stay able to act
  beside its successor.
- `.agents/docs/orchestrator-reference.md` — § Foreign managers and
  § Unclaimed spawn rows, only as the design needs.
- `.agents/harness/selftest/orchestrated.sh` — a check that the rule text
  spells each of the four.

## Assumptions

- A1: §2 reads `get_session` on the `session:` URL and uses the title only when there is no URL — evidence: `.claude/commands/orchestrator.md`, "## 2. Health pass" — confidence: high
- A2: after a respawn and before the successor's first push that URL names the old session — evidence: issue 942, read from the rule text, not reproduced — confidence: medium
- A3: three one-line fixes each opened another case — evidence: issue 942; `git log origin/main --grep=foreign` — confidence: medium

## Out of scope

- A change to `joharness.sh` or to what `dispatch` prints: the issue is the
  orchestrator's session read. Impossible without it = say so and block.
- The human-stop rules (`docs/plans/human-stop-keeps-fleet-off.md`).

## Acceptance

- The pull request body walks each of the four cases through the new rows,
  naming the row each one matches.
- The new checks in `orchestrated.sh` FAIL with the rule change reverted.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.
- A consumer's check: `./joharness.sh ci` in a synced consumer is `ci: pass`.

## Where to look

- `.claude/commands/orchestrator.md:RESPAWN` — the rows and the respawn prompt.
- `.agents/docs/orchestrator-reference.md:Foreign managers` — FOREIGN.
- `.agents/docs/orchestrator-reference.md:Unclaimed spawn rows` — the plain spawn.

## Traps

- The reading budget: the file loads every pass. Add words only with room
  (`.agents/harness/selftest/reading-budget.sh`); long reasoning goes to the reference.
- `docs/plans/human-stop-keeps-fleet-off.md`, `docs/plans/blocked-question-has-an-item.md`
  and `docs/plans/retired-before-fetch.md` edit the same file: reconcile.
- No rule reads a manager as dead from IDLE or PENDING alone.
