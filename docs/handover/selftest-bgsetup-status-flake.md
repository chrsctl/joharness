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
next: Run ci and verify, spawn the verifier at sonnet, then finish
---

## Goal

`status is running` in the runner read the background setup status file once and
failed once, turning `ci` red on a branch touching neither.

## Decisions

- A1: confirmed — `launch_background_setup` and `cmd_setup_background` both
  write the status with `>`; an emptied file at first read reproduces the
  observed failure (2026-12-22, the block run alone: before the change FAIL
  `status is running` got empty, after it 8 PASS). The race itself was not
  reproduced.

## Review

## Blockers

None.

## Where to look

- `.agents/harness/selftest.sh` — `expect "status is running"`.
- `joharness.sh:cmd_setup_background` — rewrites the status with `>`.
