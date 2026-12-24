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
next: Guard the three node reads in joharness.sh with -f and add the ci-graph-lint case
---

## Goal

A `docs/` node that is a directory (or a symlink to one) must never reach awk
or stdin in `ci`; it reads as empty and is named escaped (issue #1061).

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:node_in` — read guard.
