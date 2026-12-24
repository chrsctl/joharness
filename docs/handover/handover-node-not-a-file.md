---
workstream: handover-node-not-a-file
status: in-progress
branch: claude/handover-node-not-a-file
pr: none
plan: handover-node-not-a-file
issue: 1069
session: https://claude.ai/code/session_01J1YMK6kzLEyGgi1k8qHt4A
agent: sonnet
updated: 2026-12-24
next: running 45m: ci and verify, output /tmp/claude-0/s/258404819812/scratchpad/ci.log and verify.log; then retire, PR, finish, merge
---

## Goal

`ci` must red a node under `docs/handover/` that is not a readable file
(issue 1069).

## Decisions

- A1: confirmed — scratch clone at origin/main c8bdb4e4, `lint_graph` alone on a committed directory `docs/handover/x.md/`: `warn … no status`, rc 0 (2026-12-24).
- A2: confirmed — same run, symlink `docs/handover/y.md` to a directory: `warn … no status`, rc 0.
- Consumer check: same fixture with the fixed `joharness.sh` reds both (`unreadable`), rc 1.

## Review

- r1: (verifier) the spawn prompt told the verifier what to focus on, which `subagents.md` forbids (no change: that pass ran and its finding stands as recorded; the re-pass prompt carries no focus)
- r2: /code-review: nothing asserted that a dangling handover symlink reds, so narrowing the guard to `-d` stayed green (fixed: case added beside the dangling cases)
- r3: (verifier) code diff clean on 471a74fc: the two new directory cases fail without the fix, 261 passed with it (no change)
