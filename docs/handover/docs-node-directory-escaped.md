---
workstream: docs-node-directory-escaped
status: in-progress
branch: claude/docs-node-directory-escaped
pr: none
plan: docs-node-directory-escaped
issue: 1061
session: https://claude.ai/code/session_01J1YMK4pvAcHv9nURcQpvYN
agent: sonnet
updated: 2026-12-24
next: Verifier pass, ci, verify, then PR and merge
---

## Goal

A `docs/` node that is a directory (or a symlink to one) must never reach awk
or stdin in `ci`; it reads as empty and is named escaped (issue #1061).

## Decisions

- A1: confirmed — with `joharness.sh` at origin/main the new case's awk shim logged `docs/plans/d?y.md` (2026-12-24, ci-graph-lint topic alone).
- A2: confirmed — gawk 5.2.1 unpacked in scratch, directory and symlink nodes, `ci -v` in a scratch consumer 2026-12-24: origin/main 12 `is a directory: skipped` warnings, 4 raw-byte lines; fixed 0 and 0.
- A3: confirmed — mawk 1.3.4, same day: origin/main prints `awk: read error (Is a directory)`; fixed prints none.
- Revert check, topic alone, 2026-12-24: all of `joharness.sh` reverted = "log is empty" and "no shell read error" FAIL; only `node_in` reverted = "no shell read error" FAILS; fixed = 251 passed, 0 failed.

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:node_in` — read guard.
