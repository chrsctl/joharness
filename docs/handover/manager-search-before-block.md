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
next: Confirm ci (c2-run selftest failed once, origin/main passed), run verify and finish, open PR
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
- Scope widened into joharness.sh (dispatch_retired_edges) and dispatch.sh: the new split shape would otherwise respawn the old plan. Flag for human.
- Deviation from the plan's Scope: the kept part `needs:` every new part, not only those it reads; A4 holds only that way (review r2).
- Built without workers: four short doc edits sharing wording; one needle file.

## Rejected

- Nothing yet.

## Review

- r1: dispatch offers the old plan while a split pull request is open (fixed: retired reader holds a changed, kept plan; dispatch.sh needle)
- r2: kept part's needs: only on parts it reads lets dependents start early (fixed: needs every new part, mid-build keeps the file)
- r3: effort not carried to split parts (fixed)
- r4: SECOND READER trigger unclear for other block reasons (fixed: product:/interface: only)
- r5: question could overwrite other ## Blockers lines (fixed)
- r6: (verifier) split releases a dependent before split work is built (fixed: same as r2)
- r7: (verifier) no manager.md pointer reaches SPLIT without a question (wontfix: manager.md at its byte bound, out of scope; plan split-reaches-a-manager)
- r8: (verifier) SECOND READER trigger unclear (fixed: same as r4)
- r9: (verifier) mid-build split reads as filing the rest twice (fixed)
- r10: (verifier) challenger cannot tell which Blockers line is the question (fixed: `question:` line)
- r11: (verifier) follow-up plan lacks a consumer check (fixed)
- r12: (verifier) split of a research item is not held by dispatch (fixed: SPLIT is for a plan item)
- r13: (verifier) r2-r4 wording had no needle (fixed: three needles)
- r14: (verifier) deviation on needs: not in Decisions (fixed)

## Blockers

None.

## Where to look

- `.agents/docs/manager-reference.md:## Question`
