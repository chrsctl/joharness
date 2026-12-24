---
workstream: nonascii-unretired-file
status: review
branch: manage/nonascii-unretired-file
pr: none
plan: nonascii-unretired-file
issue: 1039
session: https://claude.ai/code/session_01J1YMK7G2aMg45TJQuwy1n7
agent: sonnet
updated: 2026-12-24
next: Run ci and verify, edge review, then retire, PR, merge.
---

## Goal

`finish` must tell a branch it has not retired a workstream file whose name is
not ASCII (issue 1039).

## Decisions

- A1: confirmed — the new selftest case failed without the fix (.agents/harness/selftest.sh, 2026-12-24: 5935 passed, 1 failed) and passes with it (5936 passed, 0 failed).
- A2: confirmed — `-c core.quotePath=false` on `fin_docs_at` alone turns that case green.

## Rejected

## Review

- r1: (verifier) a workstream file name holding `"`, backslash, tab or newline still drops out of `fin_docs_at`; also found by /code-review (wontfix: pre-existing, outside the Goal, #1047)
- r2: (verifier) other `docs/` name readers lack `core.quotePath=false`; also found by /code-review (wontfix: plan Out of scope, #1047)

## Blockers

Killed by the orchestrator 2026-12-24: no push for 73m after a nudge. Control plane's last
summary: fix pushed as dd7eccfb; no PR yet; carry on to finish? `git diff --stat origin/main...HEAD`: `.agents/harness/selftest/review.sh` 12 +, `docs/handover/nonascii-unretired-file.md` 35 +, `joharness.sh` 2 (1 +, 1 -); 3 files, 48 insertions, 1 deletion.

## Where to look

- `joharness.sh:fin_docs_at`
- `.agents/harness/selftest/review.sh` — `ADDS     docs/handover/fin.md` case
