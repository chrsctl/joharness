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
next: Run ci and verify, verifier at sonnet, retire, PR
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

## Blockers

None.

## Where to look

- `joharness.sh:lint_graph` — the two tests and the research loop.
- `.agents/harness/selftest/ci-graph-lint.sh` — `directory node` fixture.
