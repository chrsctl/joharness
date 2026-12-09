---
workstream: run-review-fixes
status: in-progress
branch: claude/eloquent-bell-bafeax
pr: none
plan: run-review-fixes
issue: none
session: https://claude.ai/code/session_01J1YMK6Xnb7nr2JfT9121bj
agent: opus
updated: 2026-12-09
next: Run ci and verify, then the verifier, then finish and the PR; then sync gx
---

## Goal

Fix what the Dec 6-9 gx runs paid for after the Dec 3-6 harness changes
(plan run-review-fixes), then sync gx, which has lagged since its update
workflow stopped running (Actions billing).

## Decisions

- Retire repair = a later commit deleting no plan carries the trailer; newest wins. Not a `retire` command: a commit is the smallest change that recovers.
- Hold fixes = every parked issue while a hold stands; it subsumes the transitive closure, so the closure loop goes.

## Review

- r1: (verifier) spawn prompt carried a diff summary and a focus list, which `subagents.md` forbids (fixed: the re-pass prompt names tier, branch, merge base and plan stem only)
- r2: (verifier) a stand-in could come from a base commit a merge of `origin/main` brought (fixed: `^base` bound, selftest case 15)
- r3: (verifier) a repair with `Outcome:` above the attribution paragraph got the same no-trailer line and hint again (fixed: stray check covers repair candidates, hint shows the paragraph, case 16)
- r4: (verifier) one stand-in covers several earlier deletes, undocumented (fixed: plans.md says so)
- r5: (verifier) under a hold a one-park fix in an earlier wave can make the base's fix wait, labelled a fix "for the red base" (fixed: label says "under the red-base hold"; the order stands, both are fixes the hold lets through and they overlap)
- r6: (verifier) dispatch-park comments still described a transitive closure (fixed)
- r7: (verifier) hint printed the plan path, docs say stem (fixed)
- r8: ci selftest red: manager.md over its byte bound and its `ref §` lint misread my line (fixed: manager.md untouched; the trailer goes on AGENTS.md Loop 7's retire line, the one the gx managers followed)
- r9: (verifier) repair hint printed a literal newline mid-command, and its `Co-Authored-By: ...` would pass if pasted (fixed: hint is a one-line command plus where the trailer goes; case 12 asserts both lines)
- r10: (verifier) a stray-repair line named neither the delete nor its plan (fixed: names both; case 16)
- r11: (verifier) r9's hint dropped the trailer from the command: pasted, it made a dud commit (fixed: the hint prints the whole `-m 'Outcome: shipped'` command; case 17 runs it as printed and goes green)
- r12: (verifier) a stray on the delete itself named the same sha twice (fixed: suffix only for a later commit; case 9 refutes it)
- r13: (verifier) re-pass prompts carried a range and a do-not-run line beyond `subagents.md`'s four fields (fixed: round 4 on, the four fields only; the tree is held still by not editing while it lives)
- r14: (verifier) a one-park fix overlap-held printed "red base waits on its own fix" (fixed: only the base's own fix, a plan naming a held issue, reads so; selftest fix52 block)
- r15: (verifier) a one-park fix in an earlier wave made the base's own fix WAIT (fixed: waves order the base's fixes alone; a one-park fix ahead of them waits; selftest fix52 block). Churn on r5: r5 renamed the label and kept the order, this separates the two roles instead
- r16: (verifier) Acceptance named no consumer-side check though the plan ships (fixed: gx `ci` after the sync)
- r17: (verifier) stale `dfix_n` comment at the per-row fix test (fixed with r14)
- r18: (verifier) the ordered-spawn fix rests on a medium-confidence cause (no change: the doc requires the whole prompt, `--ordered` and role lines both, so it holds whichever mattered)
## Blockers

None.

## Where to look

- `joharness.sh:lint_retire_outcome`, `joharness.sh:cmd_dispatch` (`dfix_n`).
