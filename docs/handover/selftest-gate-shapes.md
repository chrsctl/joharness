---
workstream: selftest-gate-shapes
status: in-progress
branch: claude/selftest-gate-shapes
pr: none
plan: selftest-gate-shapes
issue: 1014
session: https://claude.ai/code/session_01J1YMK6BXRsycfq6A42vMDs
agent: sonnet
updated: 2026-12-24
next: Retire, open the pull request, run finish, merge
---

## Goal

The selftest fixture gate reports a failed fixture command and only that (issue 1014).

## Decisions

- A1: confirmed — new `st-partial` case is green (run not red) on origin/main's selftest.sh, red with the fix (run 2026-12-24, topic list cut to selftest-shards).
- A2: confirmed — same run, `st-heredoc`.
- A3: confirmed — same run, the `case` line added to `st-meant` reds on origin/main.
- Gate pattern is no longer anchored at line start; it needs `: line <digit>` after the script path, so output merely naming a file does not match.
- Anything the scanner leaves open at a word's end = command (FAIL printed), never silent.

## Rejected

## Review

- r1: a shift in `$(( ))` read as a heredoc could hide a failing command (fixed)
- r2: a misread leaving a quote open read as assignments only, silent (fixed)
- r3: no case covered the open-`case` guard (fixed)
- r4: FAIL text cut at the first `: line `, could quote partial output (fixed)
- r5: (verifier) `$( (cat <<X` read as arithmetic, heredoc unread, false red (fixed)
- r6: (verifier) scan cost grows fast on a long capture (fixed)
- r7: (verifier) apostrophe in a backtick comment reds a tolerated capture (wontfix: scanner is no parser; red, said in the gate comment)
- r8: (verifier) indented `<<-` terminator in backticks reds (wontfix: same, said in the comment)
- r9: (verifier) `\;` before `case` reds (wontfix: same, said in the comment)
- r10: (verifier) a full output line quoting a script path and `: line N` reds (wontfix: partial lines need the unanchored read; said in the comment)
- r11: (verifier) pass over 85250b56..4d982329: 3 findings (no change)
- r12: (verifier) r6 partly fixed: text was still copied at every `c` or `e` (fixed)
- r13: (verifier) gate comment missed `! case`, `time case`, a no-blank `$((` subshell (fixed)
- r14: (verifier) pass over 4d982329..1fde8436: 4 findings (no change)
- r15: (verifier) unquoted `esac` reds shellcheck SC1010 (fixed)
- r16: (verifier) r12 slowed text with few `c`/`e`; `[ce]` pre-check added: 10800 chars, C.UTF-8, `selftest_only_assigns` alone, 2026-12-24: `abdfghij ` 1.5 s before r12 and now, `ec ec ec ` 18 s before r12, 3 s now (fixed)
- r17: (verifier) r11 counts 3 findings, two bullets follow: r13 holds two of them (no change)
- r18: (verifier) gate comment line not rewrapped (fixed)
- r19: (verifier) pass over 1fde8436..47b8dee0: 0 findings (no change)

## Blockers

None.

## Where to look

- `.agents/harness/selftest.sh:selftest_gate`, `selftest_only_assigns`.
- `.agents/harness/selftest/selftest-shards.sh:st_gate`, `st_scan`.
