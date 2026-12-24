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
next: Add selftest cases in ci-graph-lint.sh, then fix lint_graph's three tests
---

## Goal

A directory (or symlink to one) posing as a plan, requirement or research node
must red `ci` (issue 1065).

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:lint_graph` — the two tests and the research loop.
- `.agents/harness/selftest/ci-graph-lint.sh` — `directory node` fixture.
