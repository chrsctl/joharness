---
workstream: finish-unmeasured-exit-75
status: in-progress
branch: claude/finish-unmeasured-exit-75-1796386503
pr: none
plan: finish-unmeasured-exit-75
issue: none
session: https://claude.ai/code/session_01J1YMK5v5VfqT33fHwt1gnR
agent: opus
updated: 2026-12-04
next: Read selftest result (expect 0 failed); then fails-without-fix check, ci, verify, verifier, finish
---

## Goal

A failed base fetch in `finish` must not end in `finish: pass`: exit 75,
`finish: UNMEASURED`, and step 7 says 75 = retry, never merge.

## Decisions

- A1: confirmed — `checks_gate` fetch failure left `fresh="as of the last fetch"` and measured on.
- A2: confirmed — `checks_level_end` failed-fetch branch `return 0`.
- A3: confirmed — `run_check` case: 0 pass, 3 skip, `*` fail.
- A4: confirmed — `git grep -nE 'joharness.sh"? finish|cmd_finish' -- .agents/scripts .agents/harness` hits only AGENTS.md prose; `.github/workflows/ci.yml:75` is a comment. No caller branches on finish's exit code.
- `ci` folds an UNMEASURED check into its FAIL (exit 1): run_check maps 75 for every caller, and ci's exit codes stay 0/1 (out of scope to change), so a 75 there must not read as a pass.
- An unmeasured start still runs the suites (plan: "after the rest of the gate has run"); certificate, green and retest-green are not written. An END fetch failure removes those this run wrote (tracked in `wrote[]`): they are written before `checks_level_end` so `checks_outrun` can read them.
- Built by the manager directly: four files, one coupled change; no disjoint split worth a worker.

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:cmd_finish` — verdict lines.
