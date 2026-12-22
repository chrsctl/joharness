---
workstream: selftest-bgsetup-status-flake
status: in-progress
branch: manager/selftest-bgsetup-status-flake
pr: none
plan: selftest-bgsetup-status-flake
issue: none
session: https://claude.ai/code/session_01J1YMK3WzsWDf5pJ41fdWhw
agent: sonnet
updated: 2026-12-22
next: Make the "status is running" case wait, bounded, for its status; then verify and finish
---

## Goal

`status is running` in the runner read the background setup status file once and
failed once, turning `ci` red on a branch touching neither.

## Review

## Blockers

None.

## Where to look

- `.agents/harness/selftest.sh` — `expect "status is running"`.
- `joharness.sh:cmd_setup_background` — rewrites the status with `>`.
