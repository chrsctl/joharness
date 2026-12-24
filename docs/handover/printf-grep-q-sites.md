---
workstream: printf-grep-q-sites
status: in-progress
branch: printf-grep-q-sites
pr: none
plan: printf-grep-q-sites
issue: 1007
session: https://claude.ai/code/session_01J1YMK6YhQDqJipjjv91e4i
agent: sonnet
updated: 2026-12-24
next: Merge origin/main, ci, verify, retire, open the pull request, finish
---

## Goal

A `printf` match never reads as "not found" under `pipefail` (issue 1007).

## Decisions

- A1: confirmed — the plan's command printed 141 (2026-12-24, this container).
- A2: confirmed — `grep -n '^set ' joharness.sh` prints `set -uo pipefail`.
- A3: confirmed — bash appends one newline. The three `printf '%s'` sites (no newline) keep their answer: two patterns need a character, the third searches a non-empty stem.
- Built here, no worker: one mechanical edit and one topic file.

## Rejected

None.

## Review

- r1: ci shellcheck SC2143 red on the filter-in-the-middle line (fixed: one grep, no pipe)
- r2: checker missed `LC_ALL=C grep`, `command grep`, `egrep`, `|&`, `-m 1 -q` (fixed: regex widened, two planted cases)
- r3: (verifier) ci red on SC2143 at the split filter site (fixed: r1)
- r4: (verifier) finder missed prefixed grep forms, a comment after the pipe and a blank line in a split (fixed: r2, comment and blank lines skipped, one planted case)
- r5: (verifier) finder flags `printf …; git … | grep -q` on one line, where only git feeds grep; it errs loud (no change)
- r6: (verifier) comment said every planted case stood here (fixed)
- r7: `git … | gr_docs | grep -q .` in joharness.sh has the same race, outside this plan's scope (wontfix: out of scope; plan printf-grep-q-harness-scripts)
- r8: printf into grep -q stays in handover-context.sh, handover-guard.sh and selftest topics, outside this plan's scope (wontfix: out of scope; plan printf-grep-q-harness-scripts)
- r12: (verifier) pass over 8875093a..f0e6e5cb: 4 findings (no change)
- r9: (verifier) re-pass: widened finder read a later `-eq` as a `-q` flag (fixed: flags stop at a parenthesis, fixture line)
- r10: (verifier) re-pass: a quoted `| #` was cut as a comment, hiding a site (fixed: planted case)
- r11: (verifier) re-pass: follow-up plan counted five topic files, three have sites (fixed)
- r14: (verifier) re-pass: follow-up plan `scope:` omitted the three topic files it edits (fixed)
- r13: (verifier) pass over f0e6e5cb..6c59e032: 4 findings (no change)
- r15: (verifier) pass over 6c59e032..3d85cb57: 4 findings, the fourth being r13's count against three lines, closed by r14 (no change)
- r16: (verifier) follow-up plan's widened check also hits retro.sh, a `git show` pipe (wontfix: that plan's own work, noted in its Traps; plan printf-grep-q-harness-scripts)
- r17: (verifier) finder misses a split site whose trailing comment holds a quote (wontfix: none stands today; plan printf-grep-q-harness-scripts)
- r18: (verifier) finder misses brace groups, two-line quoted arguments, `(` or `|` before `-q`, `env` and backslash prefixes (wontfix: none stands today; plan printf-grep-q-harness-scripts)

## Blockers

None.

## Where to look

- `joharness.sh:retire_outcome_stray` — the fixed form.
