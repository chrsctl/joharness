---
workstream: selftest-first-name-sigpipe
status: in-progress
branch: claude/selftest-first-name-sigpipe
pr: 940
plan: selftest-first-name-sigpipe
issue: 903
session: https://claude.ai/code/session_01J1YMK3LZL1ZK3xVNCbL4ra
agent: sonnet
updated: 2026-12-22
next: Human approved merging #940 in session (2026-12-22); retire, finish, ready, merge
drafted: 940
---

## Goal

Plan selftest-first-name-sigpipe (issue 903): `ci` goes red under load with
`first name not listed` for a listed topic; the answer must not depend on timing.

## Decisions

- Merge of #940: approved by the human in this session, 2026-12-22, after the classifier denial.
- A1: confirmed — `grep -c '| *grep -q' .agents/harness/selftest.sh` on origin/main printed 2 (2026-12-22); 0 after the fix.
- A2: confirmed — `strace -f -e trace=write bash -c 'printf "%s\n" aa bb cc'` shows one write per line; 8 parallel 40 s loops of the piped form on a 60-name list: 10 to 22 failures per about 10,400 runs each (2026-12-22). Loop: `set -o pipefail; t=(); for i in $(seq 1 60); do t+=("topic-name-$i"); done; printf '%s\n' "${t[@]}" | grep -qxF -- topic-name-1 || f=$((f+1))`, 8 parallel 40 s loops counting every run in `n` and each failure in `f`.
- New case run against origin/main's loops: `./joharness.sh ci` red, only that case (5170 passed, 1 failed, 1 skipped; 2026-12-22). Reverted with `git show origin/main:.agents/harness/selftest.sh > .agents/harness/selftest.sh`.

## Rejected

## Review

- r1: (verifier) the new comment in selftest.sh named the pipe buffer as the cause; bash writes line by line (fixed)
- r2: (verifier) the new case is certain to fail on the old loops only where the pipe buffer is under its ~200 KB (fixed: the case's comment states the 4 KB-page bound)
- r3: (verifier) measured figures had no re-runnable command (fixed: commands in Decisions)
- r4: /code-review high: `joharness.sh:release_done_only` has the same pipe under `!`, so a branch with code can read as handover-only; 13 wrong in about 37,700 runs on origin/main `3396088c` (2026-12-22: 8 parallel 40 s loops of `set -o pipefail; ! printf '%s\n' $'src/a\ndocs/handover/x.md' | grep -qv '^docs/handover/'`, counting each true) (wontfix: pre-existing, outside this plan; #939)
- r5: (verifier) pass over 3396088c..240b8bca: 3 findings (no change)
- r6: (verifier) pass over 240b8bca..35931e12: r4's measured figure had no command beside it (no change)
- r7: (verifier) r4 and A2 figures now carry their commands (fixed)
- r8: (verifier) pass over 35931e12..4b72134e: 0 findings (no change)
- r9: (challenger) no document on origin/main answers the merge question (no change)

## Blockers

question: approve merging PR #940 into main? The auto mode classifier denied the manager's merge call (`gh api -X PUT repos/chrsctl/joharness/pulls/940/merge -f merge_method=merge`), reason "Destructive or Unwanted Actions".

searched: classifier, auto mode in docs/, AGENTS.md, .agents/docs/, .claude/: nearest `.agents/docs/manager-reference.md` § Refused command, which says to ask, not who may merge.

`finish` passed on `fb73e402`. The retire commit was reverted for this file only: on approval, delete this file again (`Outcome: shipped`), push, run `finish`, mark #940 ready, merge.

## Where to look

- `.agents/harness/selftest.sh:selftest_first_problems`
- `.agents/harness/selftest/selftest-shards.sh:The two FATAL halves`
