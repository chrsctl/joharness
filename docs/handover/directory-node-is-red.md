---
workstream: directory-node-is-red
status: in-progress
branch: claude/directory-node-is-red
pr: none
plan: directory-node-is-red
issue: 1065
session: https://claude.ai/code/session_01J1YMK5XyEHVB9eeS1qrBtp
agent: sonnet
updated: 2026-12-24
next: verify, re-pass, retire, PR
---

## Goal

A directory (or symlink to one) posing as a plan, requirement or research node
must red `ci` (issue 1065).

## Decisions

- A1: confirmed — the new selftest cases failed before the fix (no `unreadable` for the plan, requirement, symlink).
- A2: confirmed — both tests were `-r` alone; `-f` added.
- A3: confirmed — the consumer research case failed before the fix.
- Red evidence: the ci-graph-lint topic alone before the fix failed those four cases; after it passed them.

## Rejected

## Review

- r1: (verifier) pass over 7b96e042..dc27430e: clean (no change)
- r2: /code-review: a directory posing as a handover file still passes `ci` (wontfix: the plan puts the handover loop out of scope, filed #1069)
- r3: /code-review: a dangling link under `docs/research/` now reds, research.md said a document lints green (fixed: research.md says it reds)
- r4: /code-review: no selftest expect for the plan or consumer research symlink (fixed)

## Blockers

None.

## Where to look

- `joharness.sh:lint_graph` — the two tests and the research loop.
- `.agents/harness/selftest/ci-graph-lint.sh` — `directory node` fixture.
