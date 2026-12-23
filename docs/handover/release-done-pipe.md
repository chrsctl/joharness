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
next: Run ci, verify, verifier; then PR and merge
---

## Goal

A branch holding code must never read as a releasable `done, no pull request` claim.

## Decisions

- Scope grew by one site (r2): same file, same shape, same wrong direction; the plan's grep missed it because it spans two lines.

- A1: confirmed — the plan's command printed `wrong` (2026-12-23, this container); the new case FAILS with `joharness.sh` unfixed, passes fixed.
- A2: not re-taken — the fix removes the pipe, so nothing depends on its rate.

## Rejected

## Review

- r1: (verifier) `ci` red on the glossary: a new release.sh comment used the non-canonical word for workstream files (fixed)
- r2: (verifier) the DECAYED test in `cmd_cleanup` is a sixth negated pipe into `grep -q`, `git show` the writer: a long document reads as decayed (fixed: here-string, ci-graph-lint.sh case that fails without it)
- r3: (verifier) a here-string whose temp file cannot be written still reads as not found (wontfix: the plan prescribes the form; needs an unwritable temp filesystem, not the race #939 measured)

## Blockers

None.

## Where to look

- `joharness.sh:release_done_only` — the pipe.
