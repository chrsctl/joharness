---
workstream: retest-reader-shadow
status: in-progress
branch: manager/retest-reader-shadow
pr: none
plan: retest-reader-shadow
issue: 898
session: https://claude.ai/code/session_01J1YMK7XJLtivS58mf1mLVv
agent: opus
updated: 2026-12-22
next: Finish (retire, PR, merge)
---

## Goal

Measure, in shadow only, whether a reader of a retest's actual hunks would
rightly say which suites need a rerun (issue 898). `finish` acts as today.

## Decisions

- A1: confirmed — `joharness.sh:cmd_finish` is a shell command; it can only write files and print.
- A2: confirmed — `joharness.sh:checks_units_file` is the one channel; a check may write nothing to it.
- A3: refuted — consumer-repos.md "Resuming a timed-out run" says the check MAY report units; plan now counts `red-unnamed` runs.
- A4: confirmed — `.agents/scripts/sync-to-consumer.sh:DIRS` holds both directories.
- Unit names follow the certificate, not "a full run": #930 added a second kind of green that writes one.

## Rejected

None yet.

## Review

- r1: (plan-checker) "full green" is ambiguous since covers=branch and an unscoped RETEST write certificates too (fixed: names follow every certificate write, removal only where the gate drops it)
- r2: (plan-checker) a red run naming no unit leaves wrong=0 (fixed: `red-unnamed` in the total)
- r3: (plan-checker) retest-shadow head form, exit status, duplicate and unknown units unstated (fixed: stated)
- r4: (plan-checker) list of plans editing joharness.sh is stale (fixed: the command that lists them)
- r5: (plan-checker) "each hunk at most 200 lines" has two readings (fixed: per side per path)
- r6: (plan-checker) consumer check cannot run before the merge (fixed: scratch consumer synced from the branch)
- r7: (plan-checker) three Acceptance items do not say what failure is (fixed)
- r8: (plan-checker) unwritable by chmod does not hold for root (fixed: a directory at the path)
- r9: (plan-checker) answers file has no name or removal rule (fixed)
- r10: (plan-checker) byte count of consumer-repos.md stale (fixed)
- r11: (plan-checker) the issue's cheaper parts have no remainder line (fixed)
- r12: (plan-checker) how an unparsed line names a unit is unstated (fixed: TAB field 2)
- r13: (plan-checker) ADD on a certified unit is undefined (fixed: a RERUN)
- r14: (plan-checker) a red unit neither certified nor added leaves no trace (fixed: a NONE line)
- r15: (plan-checker) the revert check and the selftest item name no command or failure (fixed)
- r16: (plan-checker) knob values other than 0 and 1 (fixed: off)
- r17: (verifier) the head-refusal cases pass without the form check (fixed: a short prefix of the real head, and the usage text)
- r18: (verifier) an empty results file gives an all-zero total, exit 0 (fixed: refused)
- r19: (verifier) a fenced answer, or the word nothing the reader is told to send, counts as unreadable (fixed: both skipped)
- r20: (verifier) an empty reconcile file gives the same all-zero total as r18 (fixed: refused)
- r21: (verifier) `Nothing.` still counts as unreadable, and the skip is undocumented (fixed: documented; the count of a misspelt word is right)
- r22: (verifier) pass over 5b6cdab1..bc32b1f3: 2 findings (no change)
- r23: (verifier) pass over bc32b1f3..33f73e1e: 1 findings (no change)
- r24: (verifier) a hand-written reconcile file with no head line gives an all-zero total (wontfix: costs more than it catches, nothing writes such a file and the count gates nothing)

## Blockers

None.

## Where to look

- `joharness.sh:checks_catch_up` — the retest set the shadow records.
