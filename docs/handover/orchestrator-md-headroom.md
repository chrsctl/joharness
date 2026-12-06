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
next: ci running on moved blocks (22391 B); then verify, heading check, verifier, finish
---

## Goal

Free >=1000 bytes in `.claude/commands/orchestrator.md` by moving a rarely-firing block to `orchestrator-reference.md` behind a `ref §` pointer.

## Decisions

- Moved 4 unpinned blocks (Spawn skips, Release due, Role session notes, RESPAWN) to orchestrator-reference.md; no selftest pin touched. A1: confirmed (23600). A2: bound counted+10%, unchanged. A3: confirmed, lead-line paragraph left in place.

## Review

## Blockers

None.

## Where to look

- `.claude/commands/orchestrator.md` §3/§4
