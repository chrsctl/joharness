---
plan: pick-route-names-sync
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: 1015
scope: .agents/docs/consumer-repos.md
---

## Goal

A reader choosing how a consumer gets updates must find the orchestrator's
harness sync. Issue 1015: `consumer-repos.md` § Pick route does not name
`JOHARNESS_SYNC`.

## Scope

- `.agents/docs/consumer-repos.md` § Pick route — one table row, right below
  "Routine update, `update.yml` present": the orchestrator syncs,
  `JOHARNESS_SYNC=local` in the environment (`actions` only watches
  `update.yml`; anything else = off), pointing at
  `orchestrator-reference.md` § Harness sync. Trim text
  elsewhere in the same file so it stays inside its bound.

## Assumptions

- A1: the table names no such route — evidence: `grep -n JOHARNESS_SYNC .agents/docs/consumer-repos.md` hits only `JOHARNESS_SYNC_ROOT` (2026-12-24) — confidence: high
- A2: the file is 27410 bytes, bound 27484 — evidence: `wc -c`; `.agents/harness/selftest/reading-budget.sh`, `rb_bound consumer-repos.md 24986` plus a tenth (2026-12-24) — confidence: high

## Out of scope

- Raising the bound.
- Changing what the sync does, or `orchestrator-reference.md`.

## Acceptance

- `sed -n '/^## Pick route/,/^## [^P]/p' .agents/docs/consumer-repos.md | grep -c 'JOHARNESS_SYNC=local'` — `1` or more.
- `wc -c < .agents/docs/consumer-repos.md` — 27484 or less.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed.

## Where to look

- `.agents/docs/consumer-repos.md` — `## Pick route`.
- `.agents/docs/orchestrator-reference.md` — `## Harness sync`.
- `.agents/harness/selftest/reading-budget.sh:rb_bound`.

## Traps

- A trim removes words, not rules.
- Caveman file: rules only, the past is git log.
