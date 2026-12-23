---
workstream: dispatch-park-recheck-flake
status: in-progress
branch: claude/dispatch-park-recheck-flake
pr: none
plan: dispatch-park-recheck-flake
issue: 970
session: https://claude.ai/code/session_01J1YMK41yeUpc4MiYB6zK45
agent: sonnet
updated: 2026-12-23
next: retire plan and workstream file, open PR (Refs #970, Refs #989), finish, merge
---

## Goal

Plan dispatch-park-recheck-flake (issue 970): find why one park-recheck case
failed once under ci; stop the topic's three clones hiding their failure.

## Decisions

- A1: confirmed — each clone now runs through `dfstep`; broken URL (`.gone`) per clone, topic-only selftest, 2026-12-23: one FAIL naming the clone with git's stderr, no PASS for its cases (dfshallow 454 passed 1 failed; qrshallow+qrcut 451 passed 2 failed).
- A2: confirmed — `qrhuman` expects `BLOCKED: the human's`, so empty output fails it first.
- A3: confirmed — `selftest.sh:refute` prints `got:`; `run_check` prints a red stage whole.
- Load loop: detached worktree of origin/main `b4eddbc7`, `nproc` (4) `while :; do :; done` beside `./joharness.sh ci`, one log per run, 2026-12-23. 10 of 10 exit 0 (10:27 to 13:02 UTC), no `FAIL` line in any log: not reproduced. Runs 7-10 ran in a second background task with fresh busy loops.
- `qrshallow` failed alone (same day, topic only): 453 passed, 1 failed, one FAIL naming the clone.

## Rejected

## Review

- r1: (verifier) load-loop times written "17-20 min", measured gaps 16-20 (fixed)
- r2: (verifier) `qrshallow` was never failed alone, its run broke `qrcut` too (fixed: separate run, see Decisions)
- r3: (verifier) the `stale81` fixture is never written, its `printf` fails; also on origin/main `dc494fe4` (wontfix: outside the plan's two asks, filed #989)
- r4: /code-review (high): r2 claimed a separate `qrshallow` run that Decisions did not yet record; no code finding (fixed)
- r5: (verifier) pass over c342d445..3329099c: 0 findings (no change)

## Blockers

None.

## Where to look

- `.agents/harness/selftest/dispatch-park.sh:qrhuman`
