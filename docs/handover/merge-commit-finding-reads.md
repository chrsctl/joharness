---
workstream: merge-commit-finding-reads
status: in-progress
branch: manage/merge-commit-finding-reads
pr: none
plan: merge-commit-finding-reads
issue: 1040
session: https://claude.ai/code/session_01J1YMK4HJeCG1k9FdqnUYyf
agent: opus
updated: 2026-12-24
next: Settle the plan-checker's findings, then build the three walks and the cases in review.sh
---

## Goal

A workstream file first added in a merge commit is the branch's own: the
verifier-tag gate and the re-pass must read it (issue 1040, points r3 and r5).

## Decisions

- A1: confirmed — scratch repo on origin/main 8e76b83f: `none tagged (verifier) — inherited from origin/main`.
- A2: confirmed — same repo: no owed line for the file added in a merge commit.
- A3: confirmed — same repo: the walk lists it, with `--first-parent` too.
- Plan fixed on the branch: #1031 moved the lookup to `fb_workstream_at` and
  the `-S` walk now skips deletes, so the old third case passed unfixed. A file
  retired, then restored, still names the retire commit as merge base.

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:lint_ws_in_diff`, `joharness.sh:fb_workstream_at`,
  `joharness.sh:review_repass_owed`, `joharness.sh:fin_own_ws`.
