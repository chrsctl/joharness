---
workstream: frontmatter-conflict-markers-red
status: in-progress
branch: claude/frontmatter-conflict-markers-red
pr: none
plan: frontmatter-conflict-markers-red
issue: none
session: https://claude.ai/code/session_01J1YMK6zaekeZN6bQ9oiJaq
agent: sonnet
updated: 2026-12-22
next: Build the graph lint red and its selftest cases
---

## Goal

Graph lint reds node frontmatter carrying conflict markers or a duplicate key.

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:lint_graph` — walk over node files.
- `.agents/harness/selftest/ci-graph-lint.sh:lint_section` — fixture helpers.
