---
workstream: retire-outcome-stray-pipe
status: in-progress
branch: claude/retire-outcome-stray-pipe
pr: none
plan: retire-outcome-stray-pipe
issue: 994
session: https://claude.ai/code/session_01J1YMK7UAKxNHrnUVLCn226
agent: sonnet
updated: 2026-12-23
next: Run ci and verify, record the reviews, retire and open the pull request
---

## Goal

`retire_outcome_stray` misses a stray `Outcome:` line in a very large commit
message (issue 994).

## Decisions

- A1: confirmed — case 41 run against origin/main's `joharness.sh` reports `with no Outcome: trailer`, 2026-12-23; with the here-string it names the stray.
- A2: confirmed — that same red output for a first delete; `lint_retire_outcome` falls through to `continue` for a later commit whose stray is missed and whose trailers are empty.

## Review

## Blockers

None.
