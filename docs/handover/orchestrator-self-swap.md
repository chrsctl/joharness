---
workstream: orchestrator-self-swap
status: in-progress
branch: claude/866-self-retire
pr: none
plan: orchestrator-self-swap
issue: 866
session: https://claude.ai/code/session_01J1YMK45dg5SDEMYCBENghc
agent: opus
updated: 2026-12-06
next: plan-checker on docs/plans/orchestrator-self-swap.md, then build
---

## Goal

#866: the keeper's cross-session calls are denied by the cloud classifier;
the orchestrator retires itself and starts its own successor.

## Decisions

- Lineage: each self-swap deepens by one. Guard: swap only while
  `depth + 1 < limit`; else keep arming `retire=yes` in place and report.

## Rejected

None yet.

## Review

None yet.

## Blockers

None.

## Where to look

- `.agents/docs/orchestrator-reference.md:## RETIRE`
