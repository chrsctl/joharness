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

- A1: confirmed by code reading — `launch_background_setup` and
  `cmd_setup_background` both write the status with `>`, so a read can land on
  an empty file. Not reproduced by natural timing: that it caused the observed
  failure is inference from the same symptom.
- Acceptance 2 (2026-12-22): the `setup=background` block of selftest.sh run
  alone, with `: >"$bgstatus"; (sleep 1; printf '%s\n' "$saved" >"$bgstatus") &`
  added before the case's first read (`saved` = the file before): origin/main
  FAIL `status is running`, got empty; this branch 8 PASS.

## Review

- r1: (verifier) `expect` re-read the file after the loop's read, so the empty window stayed open (fixed: asserts the value the loop matched)
- r2: (verifier) A1 decision overstated and acceptance run not re-runnable (fixed: reworded, injection line recorded)

- r3: (verifier) re-pass on r1/r2: no code defect; emptied just before `expect`, 7406f0c FAIL and 3e750d8 8 PASS (no change)
- r4: (verifier) `next:` line stale (no change: file is deleted at retire)

## Blockers

None.

## Where to look

- `.agents/harness/selftest.sh` — `expect "status is running"`.
- `joharness.sh:cmd_setup_background` — rewrites the status with `>`.
