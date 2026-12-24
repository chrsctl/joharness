---
plan: sync-emoji-skip-finish
urgency: normal
agent: sonnet
effort: low
needs: none
requirement: none
serves: all
issue: none
scope: shared:.agents/scripts/sync-to-consumer.sh, shared:.agents/scripts/bootstrap-consumer.sh, shared:.agents/harness/AGENTS.md, shared:.agents/docs/consumer-repos.md
---

## Goal

"Add emoji to harness sync", and "we just don't want to run a full finish in
the child repo".

## Scope

- `.agents/scripts/sync-to-consumer.sh` — emoji on the report lines.
- `.agents/scripts/bootstrap-consumer.sh` — read the report's label after it.
- `.agents/harness/AGENTS.md`, `.agents/docs/consumer-repos.md` — a consumer
  sync runs no `finish`.

## Assumptions

- A1: bootstrap is the one reader of the report's words — evidence: `.agents/scripts/bootstrap-consumer.sh:AHEAD` and `.github/workflows/update.yml` (exit code and whole log only) — confidence: high

## Out of scope

- A change to what `finish` itself does.

## Acceptance

- `./joharness.sh ci` — `ci: pass`; SHIPS, the bootstrap topic covers the reader.
- `./joharness.sh verify` — 0 failed.

## Where to look

- `.agents/scripts/sync-to-consumer.sh:sync_file` — report lines.

## Traps

- `.agents/harness/AGENTS.md` has a byte bound: detail goes to the consumer doc.
