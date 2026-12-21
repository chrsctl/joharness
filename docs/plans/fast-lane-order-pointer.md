---
plan: fast-lane-order-pointer
urgency: normal
agent: sonnet
effort: low
needs: none
requirement: none
serves: all
issue: none
scope: shared:.claude/commands/orchestrator.md
---

## Goal

An orchestrator a human orders to "fix this typo" must reach the fast-lane spawn block (`.agents/docs/orchestrator-reference.md` § Role sessions). Its Never list says fix-code work gets "its own session (§3), or none" and names only role commands as the human's order, so it can answer "none" without opening the block.

## Scope

- `.claude/commands/orchestrator.md`, § Never, the "Do a role's work here" line: a human ordering a fast-lane fix = ref § Role sessions, spawn it.

## Assumptions

- A1: no line of `orchestrator.md` names the fast lane — evidence: `grep -c -i 'fast lane\|fast-lane' .claude/commands/orchestrator.md` prints `0` — confidence: high

## Out of scope

- The spawn block itself. Already written.
- A command or banner reading for the fast lane. Dispatch never spawns it.

## Acceptance

- `grep -c 'fast-lane fix' .claude/commands/orchestrator.md` — `1` or more.
- `./joharness.sh ci` — `ci: pass`.
- SHIPS: in a consumer after sync, the same `grep` prints `1` or more.

## Where to look

- `.claude/commands/orchestrator.md:Do a role's work here` — the line to extend.

## Traps

- Every orchestrator pass can re-read this file whole: one sentence, not a section.
