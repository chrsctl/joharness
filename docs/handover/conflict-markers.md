---
workstream: conflict-markers
status: in-progress
branch: conflict-markers
pr: none
plan: ci-passes-committed-conflict-markers
issue: none
session: https://claude.ai/code/session_01J1YMK3zFiyE2L85wtxsjsa
agent: sonnet
updated: 2026-12-21
next: Re-run probe B on canonical, graduate the answer into .agents/docs/graph.md, file the follow-up plan
---

## Goal

Settle research `ci-passes-committed-conflict-markers`: does `ci` pass a commit
whose plan frontmatter carries committed conflict markers.

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:lint_graph` — reads plan frontmatter.
