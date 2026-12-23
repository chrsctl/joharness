---
workstream: checks-bounded-lost-stop
status: in-progress
branch: claude/checks-bounded-lost-stop
pr: none
plan: checks-bounded-lost-stop
issue: 929
session: https://claude.ai/code/session_01J1YMK4V2LqeG6dwcpZ8cwJ
agent: opus
updated: 2026-12-23
next: Retire, open the PR, finish
---

## Goal

`checks_bounded` can report a command that exited 0 as timed out, after the
whole bound: its one TERM to a just-forked watcher is lost (issues 929, 921).
A command that ended in time returns its own status, within about a second
when the TERM is lost.

## Decisions

- A1: confirmed — plan-checker, 12 loops of 100 forks: 2 of 1200 lost with a parent TERM trap, 0 without, 2026-12-23.
- A2: confirmed — dropped `kill` on origin/main: `rc=124 el=5`, 2026-12-23.
- A3: confirmed — 12 loops of 250 on origin/main: 8 of 3000 returned 124, 2026-12-23.
- A4: not reproduced inside the suite, as the plan says; the code reading holds (1800 s both). The clerk ruled 921 a duplicate of 929 and nothing of it is deferred: `Closes` both.
- Entry confirmed: `7e652ac3`, merged by `bf5b9bfe` (PR #563).
- Built here, no worker: two hunks in two files, spelled out by the plan.
- Same loop with the change: 3000 calls, 0 non-zero, 21 s, 2026-12-23.

## Rejected

None yet.

## Review

- r1: (plan-checker) the stress loop can pass with calls missing (fixed: 3000 calls counted)
- r2: (plan-checker) the plan names retest-reader-shadow as queued, it is retired (fixed)
- r3: (plan-checker) "at once" is up to one watcher tick when the TERM is lost (fixed: goal says so)
- r4: (plan-checker) ci and verify items do not say what red looks like (fixed)
- r5: (verifier) pass over 8823453f..31b1c88f: 3 findings (no change)
- r6: (verifier) a TERM or HUP to the whole group ends the watcher before the trap creates the done file, which then stays (fixed: created before the tree read, removed when the watcher is dead)
- r7: (verifier) the abort case misses r6, and nothing gates the trap's done file (fixed: group TERM, group HUP and lost-stop abort cases)
- r8: (verifier) the plan's goal was loosened to about a second on a lost TERM (no change: deliberate, r3; the scope always implied the tick)
- r9: (verifier) pass over 31b1c88f..deb8881d: 2 findings (no change)
- r10: (verifier) the group HUP case reds when the suite starts with HUP ignored, as under nohup (fixed: skipped there)
- r11: (verifier) this file's goal still says "at once" (fixed)
- r12: (verifier) pass over deb8881d..606dcc28: 2 findings (no change)
- r13: (verifier) on bash 3.2 `trap -p` does not show an ignored HUP, so the skip is not taken (wontfix: only 3.2 and nohup together; the selftest uses `mapfile`, so it does not run whole on 3.2)
- r14: (verifier) the skipped HUP case still waits out its 20 s bound (wontfix: right verdict, only under an ignored HUP)

## Blockers

None.

## Where to look

- `joharness.sh:checks_bounded` — the trap, the watcher, the two stops.
- `.agents/harness/selftest/checks.sh:kb_holds` — the sourced-copy pattern.
