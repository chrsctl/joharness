---
workstream: block-recheck
status: in-progress
branch: claude/block-recheck
pr: none
plan: block-recheck
issue: 901
session: https://claude.ai/code/session_01J1YMK3eiEKXGpH335dADTM
agent: opus
updated: 2026-12-22
next: origin/main merged in; retire commit, finish, pull request Refs #901, merge
---

## Goal

A question parked on the human can go stale: the base changes what it rests on
and nobody looks again (issue 901). Give `product:` and `interface:` blocks the
recheck a `defect:` park already gets, keyed on the files the question rests on.

## Decisions

- A1: confirmed, reworded — three walks bring a block back
  (`dispatch_defect_state`, `base_moved_since`, `awaited_pr_merged`), `release_edge` releases.
- A2: confirmed — `manager-reference.md` § Label at merge.
- A3: confirmed — `dispatch_block_ts` is read for every non-defect block.
- A4: confirmed — the plan-checker reproduced 43 of 43 missed with a pathspec.
- A5: confirmed — `ci` passed on a scratch `rests:` line in this file, 2026-12-22, line removed after.
- A shallow root anywhere in the walk = no recheck: past it "not contained" is
  unproven, and git diffs the root against the empty tree.
- `rests:` entry that is absolute or holds `..` matches nothing git prints; no
  separate normalising.

## Review

- r1: (plan-checker) byte headroom is 39, not 984 (fixed: plan says trim first, bound stays)
- r2: (plan-checker) the walk misses a moved file (fixed: `--no-renames`, `core.quotePath=false`, a case)
- r3: (plan-checker) a shallow root reads as every file changed (fixed: fails the read, a case)
- r4: (plan-checker) no rule when the orchestrator reads GitHub for an answer (fixed: read first, as the human's-block row does)
- r5: (plan-checker) the recheck `next:` overwrites the question (fixed: read from the parent commit)
- r6: (plan-checker) red-base hold and slot label unstated (fixed: never in `dpark`, labelled RECHECK, a case)
- r7: (plan-checker) overlapping queued plans not named (fixed: `dispatch-next-keeps-hash` named; the rest share only append-style `shared:` files)
- r8: (plan-checker) Traps name four landed plans (fixed)
- r9: (plan-checker) Acceptance items without command or failure (fixed)
- r10: (plan-checker) A1 evidence cites one caller (fixed)
- r11: (plan-checker) no `## Issue remainder` for the deferred resolver role (no change: the part stays on open issue 901 by the requester's order, `Refs` and a `not done:` comment carry it)
- r12: (verifier) the first case stayed green under a pathspec walk; the drop needs a claim tip newer than the merge (fixed: the case is dated so, comments and plan say when git drops it)
- r13: (verifier) the bound of 2 was per workstream file name, a rename reset it (fixed: counted over docs/handover on the branch, a case)
- r14: (verifier) the directory guard was untested (fixed: a case where the base turns the file into a directory)
- r15: (verifier) re-pass: a shallow clone cut inside the claim's branch hides older rechecks, a third is offered (fixed: a shallow root in the branch walk fails the count, a case)
- r16: (verifier) re-pass: `core.quotePath=false` and `--first-parent` on the base walk untested (fixed: a non-ASCII name, a file changed and put back inside one merge)
- r17: (verifier) re-pass: the `rests:` paragraph split "neither item exists" from its list; two comment lines unwrapped (fixed)
- r18: (verifier) third pass: a recheck pulled in by a merge sits on its second parent and is not counted (fixed: research step, third fix to one counter; per branch, any file name, any parent, never past a shallow cut = every commit the branch adds to the merge base; a case)
- r19: (verifier) third pass: a standing question is pushed to the human again after each recheck (fixed: `notified=` kept until another question, a needle)
- r20: (verifier) third pass: quoted or `./` entries in `rests:` match nothing (fixed: § Question says how to write them; it fails to the human's side)
- r21: (verifier) fourth pass: "that commit's parent" read as the base commit in § Question (fixed: names the commit on the manager's branch)
- r22: (verifier) fourth pass: `--full-history` untested, a merge that kept its own workstream file (fixed: the first pulled merge is one, the comment says why)
- r23: (verifier) fourth pass: orchestrated.md said a blocked question is never respawned (fixed)
- r24: (verifier) fourth pass: `selfpark` test before `question_recheck` is dead (fixed: removed)
- r25: (verifier) fourth pass: A5 cited r5 (fixed)
- r26: (verifier) fourth pass: no case for the 40-64 hex match and the frontmatter-only count (no change: each only guards a file named `C <hex>` or a body line opening `next: Recheck: base`, and both fail to the human's side)
- r27: (verifier) pass over 19b1cde3..e35ffb24: 3 findings (no change)
- r28: (verifier) pass over 19b1cde3..cacaafbb: 5 findings (no change)
- r29: (verifier) pass over 20aee704..c1c0cf01: 3 findings (no change)
- r30: (verifier) pass over 20aee704..82f2d451: 6 findings (no change)
- r31: (verifier) pass over 82f2d451..3dd64bac: 1 findings (no change)
- r32: (verifier) fifth pass: "only by what this section names" leaves out the core path: and STARVED resumes (fixed: points to the reference's Relay and Resume)
- r33: (verifier) pass over 3dd64bac..43297708: 1 findings (no change)
- r34: (verifier) sixth pass: `next:` still named the pass over r21-r25 (no change: rewritten here, the file retires in the next commit)

## Blockers

None.

## Where to look

- `joharness.sh:cmd_dispatch` — the row.
