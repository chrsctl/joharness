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
next: Run ci, verify and the edge review, then finish
---

## Goal

`ci` must red a node under `docs/handover/` that is not a readable file
(issue 1069).

## Decisions

- A1: confirmed — scratch clone at origin/main c8bdb4e4, `lint_graph` alone on a committed directory `docs/handover/x.md/`: `warn … no status`, rc 0 (2026-12-24).
- A2: confirmed — same run, symlink `docs/handover/y.md` to a directory: `warn … no status`, rc 0.
- Consumer check: same fixture with the fixed `joharness.sh` reds both (`unreadable`), rc 1.
