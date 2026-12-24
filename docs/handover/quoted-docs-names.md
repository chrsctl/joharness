---
workstream: quoted-docs-names
status: in-progress
branch: manage/quoted-docs-names
pr: none
plan: quoted-docs-names
issue: 1047
session: https://claude.ai/code/session_01J1YMK3Q1BwF36WqPiBY4N4
agent: sonnet
updated: 2026-12-24
next: Wait for verifier and the four revert runs, then settle code-review findings (bidi names printed raw is the important one), run verify, open PR
---

## Goal

A file under `docs/` must not vanish from the name readers because git quotes
its name (issue 1047).

## Decisions

- Built without workers: one small change over shared files, so sub-tasks would be sequential.
- ci at head 706b32de: 5947 passed, 0 failed (JOHARNESS_SELFTEST=always ./joharness.sh ci, 2026-12-24).

## Rejected

## Review

## Blockers

None.
