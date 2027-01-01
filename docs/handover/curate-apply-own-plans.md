---
workstream: curate-apply-own-plans
status: in-progress
branch: claude/peaceful-bohr-988qxg
pr: none
plan: fast
issue: none
session: https://claude.ai/code/session_01J1YMK3EUwuPvSAYQNrppVD
agent: haiku
updated: 2027-01-01
next: Build the two curate changes in joharness.sh, then verify and open the pull request
---

## Goal

`curate --apply` rewrote plans the running clerk did not write, and added bare
file names from `## Scope` bullets to `scope:` as if they were root paths. The
human asked for both to be fixed in the fast lane, then synced to the consumer.

## Decisions

- `--apply` writes only plans this branch adds, the same set `ci` judges
  (`plans_in_diff`). Another plan's repair is still printed, tagged `[author]`.
- A bare name not at the root is a repair for a reader, never applied: the
  basename can match several files. One its bullet marks new is still added,
  unless `scope:` already lists a file of that name.

## Rejected

- Resolving a bare name to the one `scope:` entry that ends in it: silent, and
  the bullet stays ambiguous for the builder.

## Review

## Blockers

None.

## Where to look

- `joharness.sh:curate_shorthand`
- `joharness.sh:curate_own_plans`
- `.agents/harness/selftest/curate-apply.sh`
