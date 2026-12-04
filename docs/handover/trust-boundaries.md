---
workstream: trust-boundaries
status: in-progress
branch: claude/trust-boundaries
pr: none
plan: trust-boundaries
issue: none
session: https://claude.ai/code/session_01J1YMK5kPMDFFTRnWHwyGJu
agent: sonnet
updated: 2026-12-04
next: Record verifier findings in ## Review, delete workstream+plan files, open PR, finish, merge
---

## Goal

Plan docs/plans/trust-boundaries.md: one trust table (sources, sinks, rules, gaps).

## Decisions

- A1: confirmed — `git grep -il trust -- .agents/docs` hits handover.md, orchestrated.md, subagents.md; none is a sources/sinks table.

## Review

## Blockers

None.

## Where to look

- docs/plans/trust-boundaries.md
