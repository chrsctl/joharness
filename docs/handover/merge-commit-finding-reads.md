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
next: Retire the plan and this file, open the pull request, run finish
---

## Goal

A workstream file first added in a merge commit is the branch's own: the
verifier-tag gate and the re-pass must read it (issue 1040, points r3 and r5).

## Decisions

- A1: confirmed — scratch repo on origin/main 8e76b83f: `none tagged (verifier) — inherited from origin/main`.
- A2: confirmed — same repo: no owed line for the file added in a merge commit.
- A3: confirmed — same repo: the walk lists it, with `--first-parent` too.
- `-c` measured on real gits: `alpine/git:v2.24.3` (docker, 2026-12-24) refuses
  `--diff-merges=combined`, and lists the same adds and the same walk with `-c`.
- Plan fixed on the branch: #1031 moved the lookup to `fb_workstream_at` and
  the `-S` walk now skips deletes, so the old third case passed unfixed. A file
  retired, then restored, still names the retire commit as merge base.

## Rejected

## Review

- r1: (plan-checker) scope and out of scope disagree on a fix written to an existing file in a merge commit (fixed: in scope for the walk, a case added)
- r2: (plan-checker) the `git log -1` trap describes the code before #1031 (fixed: plan Traps)
- r3: (plan-checker) no order stated: with no commit before the merge the merge base case cannot fail (fixed: plan Acceptance)
- r4: (plan-checker) the inherited case does not say how it fails, and covers one of two lists (fixed: plan Acceptance)
- r5: (plan-checker) queued `branch-own-record-pick` edits the same lines, not named (fixed: plan Traps)
- r6: correctness pass: old and new `fb_workstream_at` agree on the last 250 merged edges (no change)
- r7: security pass: no new input is printed or run (no change)
- r8: (verifier) pass over 8e76b83f..8d187e1c: 4 findings (no change)
- r9: (verifier) no case fails without the first-parent list of merge adds (fixed: rmm-addside case)
- r10: (verifier) the inherited fix case guards no list change, against the plan's claim (fixed: plan Acceptance)
- r11: (verifier) on a git without `--diff-merges=combined` the merge base of an ordinary fix is lost (fixed: `-c`, and a case with such a git)
- r12: (verifier) a comment in `review_report` says a history walk misses merge adds (fixed: comment cut)
- r13: (verifier) pass over 8d187e1c..a1f1dabd: 2 findings (no change)
- r14: (verifier) the old-git case passes with the old flag back in `ws_merge_adds`: a later restore lists the file (fixed: read at the merge commit)
- r15: (verifier) the comment above `fb_workstream_at` is not wrapped (fixed: wrapped)
- r16: (verifier) pass over a1f1dabd..8ae1f4b3: 0 findings (no change)

## Blockers

None.

## Where to look

- `joharness.sh:lint_ws_in_diff`, `joharness.sh:fb_workstream_at`,
  `joharness.sh:review_repass_owed`, `joharness.sh:fin_own_ws`.
