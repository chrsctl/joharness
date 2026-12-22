---
workstream: stop-and-limit-recovery
status: in-progress
branch: claude/stop-and-limit-recovery
pr: none
plan: stop-and-limit-recovery
issue: 897
session: https://claude.ai/code/session_01J1YMK75iDr5vvbqGBZop2x
agent: opus
updated: 2026-12-22
next: Confirm A1 and A2 against the code, run the plan-checker, then edit
---

## Goal

Issue 897, the parts needing no maintainer call: a manager stopped by a usage
limit resumes once it lifts, a successor leaves no second live orchestrator
title, an interrupted orchestrator re-arms.

## Decisions

- None yet.

## Rejected

- None yet.

## Review

- None yet.

## Blockers

None.

## Where to look

- `.claude/commands/orchestrator.md:CRASHED` — the health table.
