---
workstream: dispatch-park-recheck-flake
status: in-progress
branch: claude/dispatch-park-recheck-flake
pr: none
plan: dispatch-park-recheck-flake
issue: 970
session: https://claude.ai/code/session_01J1YMK41yeUpc4MiYB6zK45
agent: sonnet
updated: 2026-12-23
next: Loop ci 10x under load, then dfstep the three clones in dispatch-park.sh
---

## Goal

Plan dispatch-park-recheck-flake (issue 970): find why one park-recheck case
failed once under ci; stop the topic's three clones hiding their failure.

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `.agents/harness/selftest/dispatch-park.sh:qrhuman`
