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
next: Read the full ci run, then verify each case red without its fix, run verify, review
---

## Goal

A file under `docs/` must not vanish from the name readers because git quotes
its name (issue 1047).

## Decisions

- Built without workers: one small change over shared files, so sub-tasks would be sequential.
- This commit is unverified: ci had not finished when it was made.

## Rejected

## Review

## Blockers

None.
