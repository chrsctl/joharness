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
next: running 15m: ci loop run 10 under load, output /tmp/claude-0/s/770635782920/scratchpad/logs/summary; then record counts, review, retire, PR
---

## Goal

Plan dispatch-park-recheck-flake (issue 970): find why one park-recheck case
failed once under ci; stop the topic's three clones hiding their failure.

## Decisions

- A1: confirmed — each clone now runs through `dfstep`; broken URL (`.gone`) per clone, topic-only selftest, 2026-12-23: one FAIL naming the clone with git's stderr, no PASS for its cases (dfshallow 454 passed 1 failed; qrshallow+qrcut 451 passed 2 failed).
- A2: confirmed — `qrhuman` expects `BLOCKED: the human's`, so empty output fails it first.
- A3: confirmed — `selftest.sh:refute` prints `got:`; `run_check` prints a red stage whole.
- Load loop: detached worktree of origin/main, `nproc` (4) `while :; do :; done` beside `./joharness.sh ci`, one log per run. About 20 min a run, so 10 runs need more than one 2 h background task. Runs 1-9 exit 0 (10:27 to 12:43 UTC), 16-20 min each; runs 7-10 restarted 11:55 UTC with fresh busy loops.

## Rejected

## Review

- r1: (verifier) load-loop times written "17-20 min", measured gaps 16-20 (fixed)
- r2: (verifier) `qrshallow` was never failed alone, its run broke `qrcut` too (fixed: separate run, see Decisions)

## Blockers

None.

## Where to look

- `.agents/harness/selftest/dispatch-park.sh:qrhuman`
