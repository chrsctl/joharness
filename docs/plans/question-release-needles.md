---
plan: question-release-needles
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: 1008
scope: shared:.agents/harness/selftest/orchestrated.sh
---

## Goal

Two clauses of manager-reference § Question, "Picked up at claim", have no
selftest needle: an edit could drop either and stay green (issue 1008, r27).

## Scope

- `.agents/harness/selftest/orchestrated.sh` — two needles in the `§ Question
  spells` list: the clause closing a released item that carries no
  `human-review`, and the `Either way` clause ending in `issue: none`.

## Assumptions

- A1: neither clause has a needle — evidence: `grep -n 'Either way\|It carries no' .agents/harness/selftest/orchestrated.sh` prints nothing (2026-12-23) — confidence: high
- A2: needles match the section with newlines folded to spaces — evidence: `.agents/harness/selftest/orchestrated.sh`, `mgrqfold` — confidence: medium

## Out of scope

- Changing the text of `.agents/docs/manager-reference.md`.

## Issue remainder

- r25, r26: may a session remove the leftover `human-review` label of a released `question:` issue — the question on issue 1008.

## Acceptance

- `grep -c 'Either way' .agents/harness/selftest/orchestrated.sh` — `1`.
- With either clause deleted from `manager-reference.md` (try, then restore),
  the selftest reds on its needle.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. The selftest ships to consumers.

## Where to look

- `.agents/docs/manager-reference.md`, § Question, "Picked up at claim".
- `.agents/harness/selftest/orchestrated.sh` — the loop `§ Question spells`.

## Traps

- A needle must not be satisfied by another sentence of the section.
