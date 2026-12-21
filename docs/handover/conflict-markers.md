---
workstream: conflict-markers
status: in-progress
branch: conflict-markers
pr: none
plan: ci-passes-committed-conflict-markers
issue: none
session: https://claude.ai/code/session_01J1YMK3zFiyE2L85wtxsjsa
agent: sonnet
updated: 2026-12-21
next: Run ci and verify, review, verifier, retire, PR, merge
---

## Goal

Settle research `ci-passes-committed-conflict-markers`: does `ci` pass a commit
whose plan frontmatter carries committed conflict markers.

## Decisions

- Question settled: yes, `ci` passes it. Probe B re-run on a canonical clone (base c6bc6c50, `successor-cover-wake` `needs:` conflicted, committed): `./joharness.sh ci` printed `ci: pass`. Probe A (extra need names no file, HEAD side): red on graph lint. Same need on the base side: `ci: pass`. So the first value wins.
- Check not built here: a research diff writes no code (`.agents/docs/research.md`). Plan `frontmatter-conflict-markers-red` carries it.
- Plan scopes frontmatter, not whole files: node bodies may quote markers.

## Rejected

## Review

- r1: (verifier) plan's line-1 marker check sat behind the research node test (fixed: checked before it, research case added)
- r2: (verifier) graph.md merge grep missed `=======` and `|||||||` (fixed: all four forms)
- r3: (verifier) "the other side is never read" and "markers pass ci" overclaimed (fixed: bullet reworded)
- r4: (verifier) plan A2 cited a check that does not exist yet (fixed: awk command, run here, prints nothing)
- r5: (verifier) research file still present, probe re-run recorded only here (fixed: retire commit deletes it, PR body carries the re-run)
- r6: plan asked every new case to fail without the change, the refuting one cannot (fixed: says which)
- r7: (verifier) plan's line-1 plan case passes today on missing-key reds (fixed: case matches the new message; new red adds, suppresses none)
- r8: (verifier) r5 recorded before the delete (fixed: retire commit on this branch deletes the research file, PR body carries the re-run)
- r9: (verifier) pass over a54f8f4e..0f58f14a: 2 findings (no change)

## Blockers

None.

## Where to look

- `joharness.sh:lint_graph` — reads plan frontmatter.
