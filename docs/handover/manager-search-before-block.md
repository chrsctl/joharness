---
workstream: manager-search-before-block
status: in-progress
branch: claude/manager-search-before-block
pr: none
plan: manager-search-before-block
issue: 901
session: https://claude.ai/code/session_01J1YMK5SDTEe3KmibbU4EjU
agent: sonnet
updated: 2026-12-22
next: Verifier, then PR
---

## Goal

Managers park on the human for questions the repository already answers, or
because the item is too large (issue 901 § 3). Add search-first, second-reader
and split rules before a manager may block.

## Decisions

- A1: confirmed — `grep -n -i 'search\|git grep' .agents/docs/manager-reference.md` showed no search-before-block rule.
- A2: confirmed — `grep -n -i 'split\|too large'` over manager.md and the reference showed the surveyor, long run and twin parks only.
- A3: confirmed — `.claude/agents/challenger.md` had four requirement lenses; no other agent reads a question.
- A4: confirmed — `.agents/docs/plans.md` § Dependencies: file existence IS the gate.
- A5: confirmed — throwaway clone, split branch retiring only the workstream file, 2026-12-22: `./joharness.sh ci` `ci: pass`, `finish` `finish: pass` (after `curate --apply` marked the copied scope shared:).
- Trials of lens `answered` (sonnet, general-purpose reading challenger.md, since the session's agent types predate the edit): plan-file question quoted `.agents/docs/plans.md:210`; German-comment question no finding.
- Built without workers: four short doc edits sharing wording; one needle file.

## Rejected

- Nothing yet.

## Review

- r0: no review yet (no change)

## Blockers

None.

## Where to look

- `.agents/docs/manager-reference.md:## Question`
