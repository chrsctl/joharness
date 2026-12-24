---
workstream: question-release-needles
status: done
branch: claude/question-release-needles
pr: none
plan: docs/plans/question-release-needles.md
issue: 1008
session: https://claude.ai/code/session_01J1YMK7a34L861cuj63Fvmt
agent: sonnet
updated: 2026-12-24
next: Retire, open the pull request, finish and merge
---

## Goal

Two clauses of manager-reference § Question, "Picked up at claim", have no
selftest needle (issue 1008, r27).

## Decisions

- A1: confirmed — `grep -n 'Either way\|It carries no' .agents/harness/selftest/orchestrated.sh` printed nothing before the edit.
- A2: confirmed — `mgrqfold` folds newlines; with both clauses deleted, `.agents/harness/selftest.sh` (2026-12-24) read 5792 passed, 2 failed, the two new needles.
- First needle starts at `never label it.` so only the released-and-answered bullet can satisfy it.

## Rejected

- None.

## Review

- r1: /code-review (high) on the full diff: clean pass, no findings (no change)
- r2: (verifier) clean pass, no findings; each clause deleted alone reds its own needle (no change)

## Blockers

None.

## Where to look

- `.agents/harness/selftest/orchestrated.sh` — `§ Question spells` loop.
