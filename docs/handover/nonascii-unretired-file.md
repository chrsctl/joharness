---
workstream: nonascii-unretired-file
status: in-progress
branch: manage/nonascii-unretired-file
pr: none
plan: nonascii-unretired-file
issue: 1039
session: https://claude.ai/code/session_01J1YMK4Gbj5CnyQfYvSYUjK
agent: sonnet
updated: 2026-12-24
next: Resume: read Blockers, `./joharness.sh ci`, continue the plan.
---

## Goal

`finish` must tell a branch it has not retired a workstream file whose name is
not ASCII (issue 1039).

## Decisions

- A1: confirmed — the new selftest case failed without the fix (.agents/harness/selftest.sh, 2026-12-24: 5935 passed, 1 failed) and passes with it (5936 passed, 0 failed).
- A2: confirmed — `-c core.quotePath=false` on `fin_docs_at` alone turns that case green.

## Rejected

## Review

## Blockers

Killed by the orchestrator 2026-12-24: no push for 73m after a nudge. Control plane's last
summary: fix pushed as dd7eccfb; no PR yet; carry on to finish? `git diff --stat origin/main...HEAD`: `.agents/harness/selftest/review.sh` 12 +, `docs/handover/nonascii-unretired-file.md` 35 +, `joharness.sh` 2 (1 +, 1 -); 3 files, 48 insertions, 1 deletion.

## Where to look

- `joharness.sh:fin_docs_at`
- `.agents/harness/selftest/review.sh` — `ADDS     docs/handover/fin.md` case
