---
workstream: finish-bound-kills-suites
status: in-progress
branch: claude/finish-bound-kills-suites
pr: none
plan: finish-bound-kills-suites
issue: none
session: https://claude.ai/code/session_01J1YMK31gkmfv39dtTmYHHs
agent: opus
updated: 2026-12-03
next: Confirm A1-A3 with a fixture, then build the finish signal trap and log-path line
---

## Goal

A signal to `finish` must kill the local-check process group under it, and
`finish` must name the local-check log as the run starts, so an outer bound
leaves no orphaned suite and a silent log is not mistaken for a hang.

## Decisions

- None yet.

## Rejected

- None yet.

## Review

- None yet.

## Blockers

None.

## Where to look

- `joharness.sh:checks_bounded` — the group and its trap.
- `joharness.sh:run_check` — the capture that hides progress.
