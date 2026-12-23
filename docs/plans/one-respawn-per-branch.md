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
  Settled (plan check): case 3 is absolute for a FOREIGN session `RUNNING`,
  `PENDING`, `IDLE` or in `REQUIRES_ACTION`, claimed or not, so § Foreign managers' CEILING
  frees the slot only, never the stem of a live one. DEAD for a FOREIGN one,
  which is never nudged = ARCHIVED, COMPLETED, not found, or IDLE/PENDING with
  `updated_at` past a written bound. The health table may stop ours beside a
  FOREIGN twin; it then spawns nothing.
- `.claude/commands/orchestrator.md` §2 — the IDLE/PENDING
  `nudged, unchanged = gone` row: the old session does not stay able to act
  beside its successor. Our own sessions only: a FOREIGN one is never
  stopped (case 2).
- `.claude/commands/orchestrator.md` §1 (the `@new` conversion) and §4 (the
  ledger line), and `.agents/docs/orchestrator-reference.md` § 0. Start (the
  `@new` rebuild), § Foreign managers, § Unclaimed spawn rows, § Optional tools
  (a session that cannot be stopped is not replaced), § Resume (it respawns off
  the same session read) — as the design needs. A ledger `<stem>@<head>` holds no session id today.
- `.agents/harness/selftest/orchestrated.sh` — a check that the rule text
  spells each of the four.

## Assumptions

- A1: §2 reads `get_session` on the `session:` URL and uses the title only when there is no URL — evidence: `.claude/commands/orchestrator.md`, "## 2. Health pass" — confidence: high
- A2: after a respawn and before the successor's first push that URL names the old session — evidence: issue 942, read from the rule text, not reproduced — confidence: medium
- A3: three one-line fixes each opened another case — evidence: issue 942; `git show 9d0f6fee` (the revert) and `git show 9d0f6fee^:docs/handover/stop-and-limit-recovery.md` (r24, r33, r37), read both before designing — confidence: medium

## Out of scope

- A change to `joharness.sh` or to what `dispatch` prints: the issue is the
  orchestrator's session read. Impossible without it = say so and block.
- The human-stop rules (`docs/plans/human-stop-keeps-fleet-off.md`).

## Acceptance

- The pull request body walks these through the new rows, naming the row each
  matches and getting the result stated:
  - old session ARCHIVED, our successor RUNNING and unpushed: no spawn;
  - ours gone, a FOREIGN one on the stem in `REQUIRES_ACTION`: no spawn;
  - a FOREIGN one with our title: never nudged or archived, ours still judged;
  - only a dead FOREIGN session on the stem: spawn;
  - our session IDLE, nudged, unchanged: it is stopped before its successor is
    spawned;
  - ours unclaimed and ended, a FOREIGN one `RUNNING` on the stem: no plain
    spawn;
  - a dead FOREIGN session that claimed the branch itself: RESPAWN on it.
  A case that matches no row, or a row with another result = not done.
- The new checks in `orchestrated.sh` FAIL with the rule change reverted.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.
- A consumer's check: `./joharness.sh ci` in a synced consumer is `ci: pass`.

## Where to look

- `.claude/commands/orchestrator.md:RESPAWN` — the rows and the respawn prompt.
- `.agents/docs/orchestrator-reference.md:Foreign managers` — FOREIGN.
- `.agents/docs/orchestrator-reference.md:Unclaimed spawn rows` — the plain spawn.

## Traps

- The reading budget: `orchestrator.md` was 23583 bytes of 23628 allowed
  (`wc -c`, 2026-12-23; `.agents/harness/selftest/reading-budget.sh`). Trim or
  move reasoning to the reference first; raise the bound only with the reason
  in its comment.
- `docs/plans/human-stop-keeps-fleet-off.md`, `docs/plans/blocked-question-has-an-item.md`
  and `docs/plans/retired-before-fetch.md` edit the same file: reconcile.
- No rule reads a manager as dead from IDLE or PENDING alone.
