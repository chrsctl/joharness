---
workstream: printf-grep-q-harness-scripts
status: in-progress
branch: printf-grep-q-harness-scripts
pr: none
plan: printf-grep-q-harness-scripts
issue: none
session: https://claude.ai/code/session_01J1YMK3NcMD8XQPEeuL5S8o
agent: sonnet
updated: 2026-12-24
next: Rewrite the sites, widen the finder in selftest/printf-grep-q.sh
---

## Goal

A match must never read as "not found" in the harness scripts either (plan
printf-grep-q-harness-scripts).

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `.agents/harness/selftest/printf-grep-q.sh:printf_grep_q_sites` — the finder.
