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

- AGENTS.md link added (`Untrusted text: .agents/docs/trust.md.`), 6920 bytes ≤ 7228.
- A1: confirmed — `git grep -il trust -- .agents/docs` hits handover.md, orchestrated.md, subagents.md; none is a sources/sinks table.

## Review

- r1: trust.md retro/clerk citations pointed at wrong sections (verifier) (fixed)
- r2: sibling-merge → `next:` row claimed a rule that is none; now a Gap (verifier) (fixed)
- r3: restated clerk/relay rules in Sources and Rules (verifier) (fixed)
- r4: unverified writer claims and non-exhaustive gap greps (verifier) (wontfix: reasoned table entries, plan asks for findings not proof)

## Blockers

None.

## Where to look

- docs/plans/trust-boundaries.md
