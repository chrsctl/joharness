---
workstream: foreign-dispatcher-visible
status: in-progress
branch: foreign-dispatcher-visible
pr: none
plan: foreign-dispatcher-visible
issue: none
session: https://claude.ai/code/session_01J1YMK4u8fvmHwM9yccr1ai
agent: opus
updated: 2026-12-03
next: Confirm A1-A3, run plan-checker, then edit orchestrator.md health pass
---

## Goal

Make the orchestrator see managers it did not spawn (FOREIGN: adopt, report
parent once) and give a human control session a sanctioned way to order spawns
through the orchestrator, sender confirmed from the control plane. Report #798, F8.

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `.claude/commands/orchestrator.md:## The loop` — health pass.
- `.agents/docs/orchestrator-reference.md:Relay` — who may relay.
