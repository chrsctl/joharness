---
workstream: show-c1-and-bidi
status: in-progress
branch: claude/show-c1-and-bidi
pr: none
plan: show-c1-and-bidi
issue: 1021
session: https://claude.ai/code/session_01J1YMK6Ta63b3SFCJB16qxt
agent: sonnet
updated: 2026-12-24
next: ci and verify running on the merged head; then PR (Closes #1021, Refs #1041), retire, finish, merge
---

## Goal

A branch file name printed by `fast lane`, the finding lints or `review` must
not reorder or control the terminal (issue 1021).

## Decisions

- A1: confirmed — `od -c` of the old guard on a name with U+202E and U+009B left both (rerun as the unfixed selftest copy)
- A2: confirmed — `lint_fast_lane` printed `$fast` unguarded at cc561b9a

## Review

- r1: (verifier) clean pass on the diff at 46960265, tree-state equal before and after (no change)
- r2: /code-review: a non-ASCII workstream file name passes the (verifier) tag gate, `lint_ws_in_diff` (wontfix: pre-existing, filed #1028)
- r3: /code-review: text from inside a workstream file still prints raw (wontfix: pre-existing, filed #1041)
- r4: (verifier) and /code-review: `finish` prints workstream file names raw, `fin_promote` (wontfix: outside this plan, filed #1041)
- r5: /code-review: two selftest commits did not update this file (no change: history is pushed, never rewritten)
- r6: /code-review: three of the four `sed` patterns had no case (fixed in .agents/harness/selftest/fast-lane.sh)

## Blockers

None.
