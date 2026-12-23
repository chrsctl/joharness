---
workstream: rescope-retire-outcome-stacked-base
status: done
branch: rescope-retire-outcome-stacked-base
pr: none
plan: none
issue: none
session: https://claude.ai/code/session_01J1YMK3HN5zJyF7hWvaN31z
agent: sonnet
updated: 2026-12-23
next: none — the overlap on retire-outcome.sh is real; retire-outcome-stray-pipe waits for retire-outcome-stacked-base to merge
---

## Goal

Surveyor for `rescope retire-outcome-stacked-base`: retire-outcome-stray-pipe
held behind retire-outcome-stacked-base on
`.agents/harness/selftest/retire-outcome.sh`.

## Decisions

- The holder EDITS that file IN PLACE (`rj` gains `GITHUB_BASE_REF`,
  `roo_merge_ref` gains a base argument, the plan-stem list grows), per its
  `## Scope` and its branch at 51f4e95. So the claim stays exclusive
  (manager-reference § Surveyor). The held plan already says `shared:`; no
  bare directory claim on either side. The hold is GENUINE. No pull request.

## Review

- r1: clean pass — no scope line changed, nothing to fix (no change)

## Blockers

None.

## Where to look

- `.agents/harness/selftest/retire-outcome.sh:rj` — edited by the holder.
