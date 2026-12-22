---
plan: split-reaches-a-manager
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
issue: 901
scope: shared:.claude/commands/manager.md, shared:.agents/harness/selftest/orchestrated.sh
---

## Goal

The split rule and the search-before-block rules sit in
`manager-reference.md` § Question. The only pointer a manager follows there is
for posting a `decision needed:` question, so a manager whose item is too large
but who has no question never reads SPLIT, and the search rules are met late.

## Scope

- `.claude/commands/manager.md` §3 — one pointer to § Question for an item too
  large for one session, and have it read before `status: blocked` for
  `product:` and `interface:`. The file is at 10274 of 10279 bytes on
  2026-12-22: trim other text to make room.
- `.agents/harness/selftest/orchestrated.sh` — a needle for the pointer.

## Assumptions

- A1: no pointer in `manager.md` fires for an oversized item — evidence:
  `grep -n -i 'split\|too large' .claude/commands/manager.md` shows sub-tasks
  only — confidence: high

## Out of scope

- The wording of the rules in § Question.

## Acceptance

- `grep -c -i 'too large' .claude/commands/manager.md` — 1 or more.
- `wc -c < .claude/commands/manager.md` — 10279 or less.
- Consumer check (SHIPS): in a consumer synced to the merged head,
  `./joharness.sh ci` — `ci: pass`, and the first command prints 1 or more.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.

## Where to look

- `.claude/commands/manager.md:## 3. The contract with the orchestrator`.
- `.agents/docs/manager-reference.md:## Question`.

## Traps

- The new needle must fail on the unchanged file.
