---
workstream: stacked-base-plans-and-review
status: review
branch: claude/stacked-base-plans-and-review
pr: none
plan: stacked-base-plans-and-review
issue: 1000
session: https://claude.ai/code/session_01J1YMK5TqBhcBmUv9mbCWm5
agent: sonnet
updated: 2026-12-23
next: verify, retire, open PR (Refs #1000 #1011 #1012)
- r7: (verifier) a non-ASCII workstream name is dropped by `fb_workstream`, no re-pass owed; pre-existing (wontfix: outside the item, #1012)
- r8: (verifier) pass over df5cad80..2cde3edf: 0 findings (no change)
---

## Goal

Issue 1000: on a stacked merge ref, `plans on this branch` and `review` still
measure against `origin/main`. See the plan.

## Decisions

- A1: confirmed — the three functions read `origin/${HANDOVER_BASE_BRANCH:-main}`.
- A2: confirmed — `lint_base_ref`, `lint_stacked_main`, `lint_merged_tree`, `lint_from_main` are on origin/main.

- `review_report` decides a stacked file is inherited by content
  (`lint_from_main` against the base+main tree); `review_repass_owed` skips
  main's commits by history (`^main`), because a retired file has no content
  left to compare.
- #1000 bullets 2 to 4 (local runs, raw path, quoted stem) not built: `Refs`.

## Review

- r1: (verifier) a stacked head's non-ASCII workstream file read as inherited (fixed: content test, case added)
- r2: (verifier) a file added in a merge commit read as inherited (fixed: content test, case added)
- r3: (verifier) `--full-history` on the `-S` walk had no case (fixed: case asserts the merge base)
- r4: (verifier) and /code-review: workstream file not updated in the code commit (fixed)
- r5: /code-review: on a `main`-based merge ref a retired fixed finding owes no re-pass; pre-existing, reproduces (wontfix: outside the item, #1011)
- r6: /code-review: finding checks still measure against `main` on a stacked ref (wontfix: the plan names two checks, #1012)
- r7: (verifier) a non-ASCII workstream name is dropped by `fb_workstream`, no re-pass owed; pre-existing (wontfix: outside the item, #1012)
- r8: (verifier) pass over df5cad80..2cde3edf: 0 findings (no change)

## Blockers

None.
