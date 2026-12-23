---
workstream: sweep-skips-abandoned-branches
status: in-progress
branch: claude/sweep-skips-abandoned-branches
pr: none
plan: sweep-skips-abandoned-branches
issue: 961
session: https://claude.ai/code/session_01J1YMK4Nyi5iZYd32aNjRp9
agent: sonnet
updated: 2026-12-23
next: Narrow joharness.sh:clerk_replan_nums, add the four selftest cases, update clerk-sweep.md
---

## Goal

`clerk sweep` must list a retired plan's issue even when an abandoned branch still adds a plan naming it (issue 961).

## Decisions

## Review

## Blockers

None.

## Where to look

- `joharness.sh:clerk_replan_nums` — the walk to narrow.
