---
workstream: blocked-reason-line
status: review
branch: claude/blocked-reason-line
pr: none
plan: blocked-reason-line
issue: none
session: https://claude.ai/code/session_01J1YMK4JYoxdSr8tVmqeXVX
agent: sonnet
updated: 2026-12-22
next: retire, open PR, merge
---

## Goal

`dispatch` shows which blocked managers share one outside-cause reason word, so one answer can release several.

## Decisions

- A1: confirmed - `grep -n "manager(s) blocked\|BLOCKED: the human's" joharness.sh` shows one flag and one count line.
- A2: confirmed - `cmd_dispatch` gathers `mergewait` per row and groups it in `awk`.
- No worker subagents: the build is one short hunk plus its cases, smaller than a worker prompt for it.
- With the `joharness.sh` hunk stashed, `bash .agents/harness/selftest.sh` (2026-12-22): 4823 passed, 2 failed (the two cases expecting the line); with it, 4825 passed, 0 failed (at 9bcfa919).
- Consumer side (2026-12-22): a scratch repo holding only the harness files of 92f827a5 and two `credentials:` claims; `./joharness.sh dispatch` exit 0, line printed for both stems. A copy, not a real consumer's sync.

## Rejected

None.

## Review

- r1: (verifier) cases ii and iv passed with their own rows absent, `mgr-beta` alone satisfying the count guard (fixed: each expects its own two rows)
- r2: /code-review: case iii passed with reason-less blocks grouped, each having its own key (fixed: czc and czd share `Human:`, refute added)
- r3: /code-review, pre-existing: two workstream files on one branch both read the first file, so one block can count twice (wontfix: outside this plan's scope, reproduced on origin/main 7e27c4a5, filed #917)
- r6: (verifier) pass over 9bcfa919..92f827a5: 2 findings (no change)
- r4: (verifier) re-pass: the unanchored pattern `*credentials:*` passed case iii, only one row matching it (fixed: czc and czd carry the same text; that mutant now reds, 4827 passed, 1 failed)
- r5: (verifier) re-pass: the Decisions count named no commit (fixed: names 9bcfa919)
- r7: (verifier) pass over 92f827a5..70ea230f: 1 finding (no change)
- r8: (verifier) no case expected a `github:` line, so dropping that word stayed green (fixed: a case with two of each word; the `credentials:*`-only mutant now reds)
- r9: (verifier) pass over 70ea230f..9c80dcfd: 1 finding (no change)
- r10: (verifier) r8's line landed one commit after its fix e4091aa9 (no change: history is not rewritten on a pushed branch)

## Blockers

None.
