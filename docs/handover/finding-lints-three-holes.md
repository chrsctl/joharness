---
workstream: finding-lints-three-holes
status: review
branch: manage/finding-lints-three-holes
pr: none
plan: finding-lints-three-holes
issue: 1028
session: https://claude.ai/code/session_01J1YMK6UXPNm7JX6oDuEVcs
agent: sonnet
updated: 2026-12-24
next: Retire, open the PR, merge
---

## Goal

Three holes in how a branch's own workstream files are found (issue 1028): a
non-ASCII name reads as inherited, a retired `window` waiver is lost on a
merge ref, and a file first added in a merge commit escapes the finding lints.

## Decisions

- A1: confirmed — the new `review.sh` case reds without the fix (run against origin/main's `joharness.sh`, `./joharness.sh ci`, 2026-12-24).
- A2: confirmed — same run, the `broken-windows.sh` merge ref case reds.
- A3: confirmed — same run, the three merge-commit add cases red.
- A4: confirmed — scratch repo, git 2.43.0: `log --merges --diff-merges=combined --diff-filter=A` lists only files new against every parent (an `AM` file is left out).
- `bw_waived` adds a second list (tip, merge-base with `lint_base_ref`) rather than moving the first: a stacked base's live waivers stay counted.

## Rejected

## Review

- r1: (verifier) no case covered `^not` on the merge-commit walk in `fin_own_ws` (fixed: fld-top case in review.sh)
- r2: (verifier) `fin_own_ws` comment left unreflowed (fixed)
- r3: /code-review: `lint_ws_in_diff` reads no merge-commit adds, so the tag gate calls such a file inherited (wontfix: the plan's Out of scope, filed #1040)
- r4: /code-review: `finish` does not see a non-ascii workstream file, `fin_docs_at` (wontfix: pre-existing, filed #1039)
- r5: /code-review: `fb_workstream` reads no merge-commit add, so no re-pass is owed (wontfix: pre-existing, filed #1040)
- r6: /code-review: no case for a stacked head's own retired waiver (fixed: bwown case in broken-windows.sh)
- r7: (verifier) pass over 8a508d3b..bbb6050c: 3 findings (no change)
- r8: (verifier) the merge-commit walk lost a retired file once main was merged (fixed: --full-history on both walks at the reconcile with #1027; case in review.sh)
- r9: (verifier) no case for `^main` in `bw_waived` (fixed: bwhigh case in broken-windows.sh)
- r10: (verifier) the spawn prompt named a commit that is not the merge base (no change: prompt error, the pass read the whole diff)
- r11: (verifier) pass over bbb6050c..429b4185: 3 findings (no change)
- r12: (verifier) `fb_workstream` misses lines written only in a merge commit, so it read this record stale (wontfix: pre-existing reader, recorded on #1040)
- r13: (verifier) r9's last fix, 26418ec7, landed without this file (no change: pushed history)
- r14: (verifier) a git without `--diff-merges=combined` would skip merge-commit adds silently (wontfix: reasoned only, outside the plan's Acceptance, recorded on #1040)

## Blockers

None.

## Where to look

- `joharness.sh:lint_ws_in_diff`, `joharness.sh:bw_waived`, `joharness.sh:fin_own_ws`.
