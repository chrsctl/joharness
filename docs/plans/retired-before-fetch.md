---
plan: retired-before-fetch
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
issue: 944
scope: shared:.claude/commands/orchestrator.md, shared:.agents/harness/selftest/orchestrated.sh, shared:.agents/harness/selftest/reading-budget.sh
---

## Goal

Pass entry asks for `git fetch origin main` ahead of the **Retired.** check,
which reads only `get_session`. Fired wakes on retired sessions skipped the
fetch and were right to: there is nothing to fetch for. The rule should say
what a retired pass needs, so a skipped step is not a habit the next pass
copies.

## Scope

- `.claude/commands/orchestrator.md`, "## Pass entry" — **Retired.** runs
  first, before the fetch; the fetch and the two wake fields follow, ahead of
  every other check (Cover, superseded, Duplicate, Heartbeat, Harness).
- `.agents/harness/selftest/orchestrated.sh` — the order: Retired before the
  fetch, the fetch before Cover. Compare positions in the text: `pe_order`
  reads bullet labels and cannot see a fetch written in prose. An existing
  assertion requires the literal `Run Retired first, then Cover, the
  superseded check`: keep that wording or update the assertion with it.

## Assumptions

- A1: **Retired.** reads nothing the fetch changes — evidence: `.claude/commands/orchestrator.md`, "## Pass entry", Retired: `get_session` and the title only — confidence: high
- A2: three fired `cover=yes` wake turns ran no fetch, with no effect — evidence: issue 944 r3 (`list_events`, not re-taken) — confidence: medium

## Out of scope

- The cover wake's arm time (issue 944 r2): one turn cut by an archive; the
  rule already says when.
- Forcing a sample of Cover's other branches (issue 944 r1).
- The COVER WAKE text in `orchestrator-reference.md`.

## Acceptance

- The new order check FAILS with the `orchestrator.md` change reverted, passes
  with it.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.
- A consumer's check: `./joharness.sh ci` in a synced consumer is `ci: pass`.

## Where to look

- `.claude/commands/orchestrator.md:Pass entry` — the order.
- `.agents/harness/selftest/orchestrated.sh:pe_order` — the existing order check.

## Traps

- The reading budget: `orchestrator.md` was 23583 bytes of 23628 allowed
  (`wc -c`, 2026-12-23; `.agents/harness/selftest/reading-budget.sh`). Move
  words, add few; raise the bound only with the reason in its comment.
- `docs/plans/one-respawn-per-branch.md`, `docs/plans/human-stop-keeps-fleet-off.md`
  and `docs/plans/blocked-question-has-an-item.md` edit the same file: reconcile.
