---
workstream: ci-stage-output-escaped
status: in-progress
branch: manage/ci-stage-output-escaped
pr: none
plan: ci-stage-output-escaped
issue: 1056
session: https://claude.ai/code/session_01J1YMK4nPd1ocRa2oq7WcxU
agent: sonnet
updated: 2026-12-24
next: Verify ci and verify, verifier review, then PR and merge
---

## Goal

Issue 1056: ci stages broken windows, churn, retro reads, graph lint, plans on
this branch and review must not print bidi or C1 bytes raw.

## Decisions

- A1: confirmed — bidi cases in broken-windows, ci-churn, retro are red with HEAD's joharness.sh.
- A2: confirmed — review and graph lint symlink cases red with HEAD's joharness.sh.
- A3: confirmed — `?.md` graph lint assertions pass without the fix.
- A4: confirmed — same run, all four node directories in one fixture.
- Plans on this branch never lists a dangling plan (`plans_in_diff` needs `-f`), so
  no `?.md` there for it: the case adds a regular C1-named plan so the section prints.

## Rejected

## Review

- r1: (verifier) spawn prompt held more than subagents.md allows: example probes, no merge base sha (no change)
- r2: (verifier) both new guards in `lint_plans_in_diff` unreachable for a dangling link (`plans_in_diff` needs `-f`); kept, they cover an unreadable plan file (no change)
- r3: (verifier) the graph-lint case leaves the empty `docs/product` removed; no later case needs it (no change)
- r4: a `.md` node that is a directory passes `-r`; gawk would name it raw (wontfix: pre-existing, outside the plan, #1061)
- r5: `feedback.sh` runs extracted `ci_churn` without `fast_lane_show` (fixed)
- r6: `ci_broken_windows` started `tr` and `sed` per hit; `fb_show` now (fixed)
- r7: a `?` path cannot be copied into the waiver or trailer; the plan asks for `?`, raw name from `git diff --name-only` (no change)

## Blockers

None.

## Where to look

- `joharness.sh:fast_lane_show` — the guard.
