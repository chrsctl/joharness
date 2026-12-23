---
workstream: release-done-pipe
status: in-progress
branch: claude/release-done-pipe
pr: none
plan: release-done-pipe
issue: 939
session: https://claude.ai/code/session_01J1YMK6sjtA6sdzy56cb7GQ
agent: sonnet
updated: 2026-12-23
next: Replace the five negated pipes with here-strings, add the release.sh case
---

## Goal

A branch holding code must never read as a releasable `done, no pull request` claim.

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:release_done_only` — the pipe.
