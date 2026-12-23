---
workstream: selftest-fixture-failure-reds
status: in-progress
branch: claude/selftest-fixture-failure-reds
pr: none
plan: selftest-fixture-failure-reds
issue: 1002
session: https://claude.ai/code/session_01J1YMK3fhGL4M4dGwEG7qqC
agent: opus
updated: 2026-12-23
next: Verifier re-pass over the fix commit, then retire commit, PR, finish, merge
---

## Goal

A selftest fixture command that fails outside `expect` / `refute` must turn
the run red (issue 1002).

## Decisions

- Mechanism (b), the `ERR` trap. Measured 2026-12-23 on `origin/main`
  (`.agents/harness/selftest.sh`, 5700 passed, 0 failed, 1 skipped): (a)
  matches 20 lines that are no `PASS|FAIL|SKIP`, step, blank or 4-space detail
  line, most of them chatty success (`Automatic merge went well`); (b) logs
  1659 events, 504 at the topic's own level, 70 of those left after exempting
  assignment-only commands (39 distinct file:line, caller and helper both
  counted). (a) needs fewer edits but cannot see a failure that prints
  nothing, and `checks.sh` alone builds most of its fixture behind
  `2>/dev/null`; the Goal has no stderr condition.
- `NAME=x cmd` is told from `NAME="$(cmd)"` by a word scanner: a `^NAME=` regex
  exempts every `GIT_AUTHOR_DATE=... git commit` and hid 54 of the 70 events.
- Not covered, stated in the runner's comment: commands inside `$( )`, a
  `( )`'s commands before its last, anything bash exempts (`if`, `||`, and the
  body of a function called there), background jobs.
- A1: confirmed — `set -uo pipefail`, no `-e`; topics sourced to a file.
- A2: confirmed — reproduced by the plan-checker with the `mkdir -p` removed.
- A3: confirmed as unknown, now measured: see the first bullet.
- Real broken fixtures found, fixed: `guard.sh` (the bare origin's HEAD named
  no branch, so the clone had no main and "main moves" was never pushed: the
  stale-base case asked nothing); `checks.sh` (`git rm` of a file only another
  branch has, so nothing was removed); `dispatch-park.sh` (a commit with
  nothing to commit after an `-s ours` merge).

## Rejected

## Review

- r1: (plan-checker) no acceptance case covers the inline half (fixed)
- r2: (plan-checker) the selection rule favours a mechanism blind to silent failures (fixed)
- r3: (plan-checker) two queued plans editing the same topic files are unnamed in Traps (fixed)
- r4: (plan-checker) `scope: none` leaves out the two files Scope names (wontfix: the plan retires with this branch, no wave reads it again)
- r5: (plan-checker) "removes no call" has two readings (wontfix: the diff meets the stricter one, no removed line)
- r6: (plan-checker) the exemption is described by one shape only (fixed)
- r7: (plan-checker) "indented detail line" in (a) is undefined (wontfix: (a) is not built; its count names the 4-space reading)
- r8: (plan-checker) "captured" does not say whether stderr is (fixed)
- r9: (plan-checker) the stays-green case passes with no gate and does not say so (fixed)
- r10: self passes, correctness, security, does-it-reproduce: the nested run under `|| rc=$?` was exempt from the trap, so `st_gate` proved nothing; a topic ending in a failed capture was red (fixed)
- r11: (verifier) pass over c1d31578..d17b7556: 4 findings (no change)
- r12: (verifier) a failed redirect on a group or loop after an assignment is silent in the runner's inline half (wontfix: bash leaves nothing to read there, no inline line has the shape; stated in the runner's comment)
- r13: (verifier) the same in a topic when the redirect list starts with `2>/dev/null` (wontfix: same limit, no topic line has it; stated in the comment)
- r14: (verifier) an error line left by a tolerated failure makes the next exempt capture red (wontfix: loud, and the FAIL quotes the line it read; stated in the comment)
- r15: (verifier) a backtick capture holding a space read as a command (fixed)

## Blockers

None.

## Where to look

- `.agents/harness/selftest.sh:selftest_unit` — sources each topic; the gate's place.
