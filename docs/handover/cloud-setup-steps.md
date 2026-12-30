---
workstream: cloud-setup-steps
status: in-progress
branch: claude/cloud-setup-steps
pr: none
plan: fast
issue: none
session: https://claude.ai/code/session_01J1YMK3baTQuGNRL86J8rzE
agent: haiku
updated: 2026-12-30
next: Verifier pass, ci, verify, then retire this file, open and merge the PR and sync gx.
---

## Goal

The human: move a cloud environment's setup steps into the repo, fail safely,
reusable for other repos; land it here, then sync to gx. gx's inline setup
script named a folder a rename had moved, and every new session died at start.

## Decisions

- The repo holds a list, one command a line; `joharness.sh cloud-setup` runs
  it. A subcommand, not a new script: `joharness.sh` already ships everywhere.
- Exit is always 0, so failures would be silent: session start repeats them.
- `JOHARNESS_SETUP_TIMEOUT` bounds one step; no new knob.

## Rejected

- Loop logic inside the environment's setup script: a copy outside git to edit
  by hand in every environment.

## Review

- r1: own read; a step ignoring TERM outlived its bound (fixed)
- r2: (verifier) outside a git checkout failures reach stderr only, not session start (no change: a cloud container clones the repo with git)
- r3: (verifier) a deleted steps file left its old FAILED lines at session start (fixed)
- r4: (verifier) the documented setup script needs the checkouts' parent as cwd, unstated (fixed)
- r5: (verifier) a local `log` shares the name of the `log` function (fixed)
- r6: (verifier) re-pass over the fix commit, nothing found (no change)

## Blockers

None.

## Where to look

- `joharness.sh:cmd_cloud_setup`
