---
workstream: orchestrator-md-headroom
status: in-progress
branch: claude/orchestrator-md-headroom
pr: none
plan: orchestrator-md-headroom
issue: 872
session: https://claude.ai/code/session_01J1YMK55bTzuXEk3VFfTcYM
agent: sonnet
updated: 2026-12-06
next: ci rerun on 22566 B version; then verify, verifier, finish
---

## Goal

Free >=1000 bytes in `.claude/commands/orchestrator.md` by moving a rarely-firing block to `orchestrator-reference.md` behind a `ref §` pointer.

## Decisions

- Moved unpinned blocks (Spawn skips, Release due, Role session notes, Idle wakes incl. harness= recompute; RESPAWN paragraph is pinned, kept) to orchestrator-reference.md; no selftest pin touched. A1: confirmed (23600). A2: bound counted+10%, unchanged. A3: confirmed, lead-line paragraph left in place.

## Review

- r1: Recompute harness= trigger sat on the never-sleep line, away from the arm step (verifier) (fixed: own pointer line before RETIRE)
- r2: release DUE pointer drops trigger detail (verifier) (no change: pointer by design, text intact in ref)

## Blockers

None.

## Where to look

- `.claude/commands/orchestrator.md` §3/§4
