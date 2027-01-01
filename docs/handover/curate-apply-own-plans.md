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
next: running 15m: verifier, ci and verify on this head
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
  unless the tree or `scope:` already holds a file of that name.

## Rejected

- Resolving a bare name to the one `scope:` entry that ends in it: silent, and
  the bullet stays ambiguous for the builder.

## Review

- r1: (verifier) "created by the loader" read as new, so a bare name of an existing deeper file still reached `scope:` (fixed)
- r2: (verifier) no case for a bare name that is at the root (fixed)
- r3: (verifier) `plans.md` said never added, the new-file exception was missing (fixed)
- r4: (verifier) the repair text misled when `scope:` already has the full path (fixed: it names the bullet)
- r5: (verifier) report mode now runs `lint_merged_tree`, loose objects on a stacked head (wontfix: `ci` does the same, only on a stacked head)
- r6: /code-review: with no merge base the report tagged every plan `[author]` (fixed: `[unmeasured]`)
- r7: (verifier) an untracked deeper file was not seen (fixed)
- r8: (verifier) the `plans.md` line on new files was unclear (fixed)
- r9: (verifier) the repair text is the same when `scope:` has the full path (wontfix: the bullet still needs it)

## Blockers

None.

## Where to look

- `joharness.sh:curate_shorthand`
- `joharness.sh:curate_own_plans`
- `.agents/harness/selftest/curate-apply.sh`
