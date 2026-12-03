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
next: ci rerun after manager.md trim (/tmp/claude-0/ci2.out); then verify, verifier review, retire commit, PR, finish
---

## Decisions

- A1: confirmed — `cmd_release` area: joharness.sh:3327 treats abandoned as released; plain release refuses live claims.
- A2: confirmed — `grep -n abandoned joharness.sh`: line 1653 lints status enum incl. abandoned; 3327 "claim was RELEASED (status: abandoned)".

## Review
