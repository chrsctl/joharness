---
workstream: planned-skips-abandoned-branches
status: in-progress
branch: claude/planned-skips-abandoned-branches
pr: none
plan: planned-skips-abandoned-branches
issue: 976
session: https://claude.ai/code/session_01J1YMK4D2uc93NgetWqBcYq
agent: sonnet
updated: 2026-12-23
next: Build the clerk_issue_nums abandoned filter, then cases and docs
---

## Goal

`./joharness.sh clerk` must not list an issue as planned when its only plan
sits on an abandoned branch (#976).

## Decisions

- none yet

## Rejected

- none yet

## Review

## Blockers

None.

## Where to look

- `joharness.sh:clerk_issue_nums`, `joharness.sh:clerk_replan_nums`.
