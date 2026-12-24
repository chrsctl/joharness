---
workstream: finding-lints-stacked-quoted
status: in-progress
branch: manage/finding-lints-stacked-quoted
pr: none
plan: finding-lints-stacked-quoted
issue: 1012
session: https://claude.ai/code/session_01J1YMK4keT1ifaVgWWKUPSM
agent: sonnet
updated: 2026-12-24
next: Run ci and verify, then verifier, then finish
---

## Goal

Issue 1012: a branch answers for its own review findings, and for all of them —
stacked merge ref, retired file on a merge ref, non-ASCII workstream name.

## Decisions

- A1: confirmed — new case "stacked: the base's findings leave ... green" reds all three without the fix.
- A2: confirmed — same case reds `finding routes` without the fix.
- A3: confirmed — "a non-ascii workstream name owes a re-pass" fails without the fix.
- Research on r8/r9/r11 (fix undoing a fix): "read a side branch's retired file" vs "read the
  branch's own last version". History gives no one last version across two delete lines, and
  the unstacked side-branch gap is pre-existing. So the fallback is gone; both shapes are #1027.
- `lint_ws_content` takes the tip, `fin_own_ws` the tip and main, as optional arguments passed by
  the three lints only: `lint_plans_in_diff`, `fin_promote`, `bw_waived` keep their answers.
  The walk ends at `merge_ref_tip`, so a merge ref answers as the branch head does.

## Review

- r1: (verifier) a stacked head's file added and retired on a side branch read empty in the three lints (wontfix: same history simplification as unstacked, filed #1027)
- r2: (verifier) and /code-review: non-ASCII file with untagged findings reads as inherited, `lint_ws_in_diff` (wontfix: outside this item, filed #1028)
- r3: /code-review: a window waiver retired before a merge ref is lost, `bw_waived` (wontfix: pre-existing, filed #1028)
- r4: (verifier) a file first added in a merge commit escapes the three lints (wontfix: pre-existing, filed #1028)
- r5: /code-review: retired file lost after merging a main that changed docs/handover (wontfix: pre-existing, filed #1027)
- r6: (verifier) and /code-review: nothing covered leaving out what a merge of main brought to the lints (fixed: case added, fails without the `^main` walk)
- r7: (verifier) and /code-review: the main merge ref case never moved main, comment false (fixed)
- r8: (verifier) the side-branch fallback read main's newer file of the same name (fixed)
- r9: (verifier) the side-branch fallback read the version before a merge commit wrote the verdict (fixed)
- r10: (verifier) not stacked, a side branch's retired file is never listed (wontfix: pre-existing, filed #1027)
- r11: (verifier) the bounded delete search read an older version on two delete lines or a merge-commit removal, and dropped a file only a merge commit removed (fixed: fallback and search removed)
- r12: (verifier) the merge-commit fallback and verdict cases did not test what they claimed (fixed: removed with the code)
- r13: (verifier) stacked, a reused name living only on a side branch reads the base's retired file (wontfix: pre-existing, filed #1027)
- r14: (verifier) the Decisions line gave `lint_ws_content` a main argument; record only (no change)
- r15: (verifier) pass over 2dbbfa76..beeb7018: 3 findings (no change)

## Blockers

None.

## Where to look

- `joharness.sh:lint_finding_markers` — and `_ids`, `_routes`, `lint_ws_content`, `fb_workstream`.
