---
workstream: manager-abandon-owned-item
status: in-progress
branch: mgr-abandon-owned
pr: none
plan: manager-abandon-owned-item
issue: none
session: https://claude.ai/code/session_01J1YMK5p65rAyMaiZ3uRjhC
agent: sonnet
updated: 2026-12-03
next: ci3 (/tmp/claude-0/ci3.out) must pass; then retire commit (delete workstream + plan), PR, finish, merge
---

## Decisions

- A1: confirmed — `cmd_release` area: joharness.sh:3327 treats abandoned as released; plain release refuses live claims.
- A2: confirmed — `grep -n abandoned joharness.sh`: line 1653 lints status enum incl. abandoned; 3327 "claim was RELEASED (status: abandoned)".

## Review

- r1: (verifier) lost rule 'Send nothing for your merge' (fixed: moved to ref § Waiting on finish)
- r2: (verifier) 'you filed' dropped (fixed: restored)
- r3: (verifier) upstream-report paragraph tone (no change: rule kept)
- r4: (verifier) selftest pin literal-brittle (no change: spelling case by design)
