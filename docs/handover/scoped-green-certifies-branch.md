---
workstream: scoped-green-certifies-branch
status: in-progress
branch: manager/scoped-green-certifies-branch
pr: none
plan: scoped-green-certifies-branch
issue: none
session: https://claude.ai/code/session_01J1YMK5wcXeYPV3ZctBWbBm
agent: opus
updated: 2026-12-22
next: Verifier pass over the r24 fix, then retire, open the pull request, finish
---

## Goal

A consumer's scoped green that ran every suite the branch feeds should root
the finish loop, so a base merge touching nothing the branch feeds gets a
CATCH-UP instead of all those suites again. Loosens the merge gate; direction
approved by the human on pull request 928.

## Decisions

- A1: confirmed — `checks_gate` writes the certificate only with `CHECKS_SCOPED` = 0.
- A2: confirmed — `checks_local_check` tests the marker with `-f` alone.
- A3: confirmed — `checks_catch_up`: `resolved` joins `rset`, else `stray`; `n` = 0 is the full run.
- A4: confirmed for `checks_outrun`; grep finds no other reader of the certificate file.
- `--scope` is a consumer interface pull request 928 leaves to the human's veto. Built: it only narrows what a certificate carries. Flagged in the pull request body.

## Rejected

## Review

- r1: (plan-checker) `(branch's suites)` against the `full run` line the acceptance quotes (fixed: plan says CATCH-UP, RETEST and IN REACH carry it, `full run` does not)
- r2: (plan-checker) `certified for a later` can be false after an end fetch failed (fixed: printed after `checks_level_end`, for every certificate written)
- r3: (plan-checker) no way to test the 60 s bound (fixed: the shorter of 60 s and the local-check bound; no new knob)
- r4: (plan-checker) list of corrected sentences incomplete (fixed: three added)
- r5: (plan-checker) approval does not cover `--scope` (no change: #928 offers it for the human's veto)
- r6: (plan-checker) queued plans sharing files not all named (wontfix: all `shared:`, the base merge handles them)
- r7: (plan-checker) `--scope` comparison not byte-defined (fixed: `cmp`)
- r8: (plan-checker) RETEST whose path file could not be written is ambiguous (fixed: keyed on the gate's class)
- r9: (plan-checker) guard-removal acceptance names no procedure (fixed)
- r10: (plan-checker) no failure look on the suite items (fixed)
- r11: (plan-checker) chrsctl/gx counts cannot be re-run from the plan (no change: outside this session's repository scope; motivation, not acceptance)

- r12: (verifier) r5's verdict cites no route, `ci` red (fixed: cites #928)
- r13: (verifier) the retest-shaped resume guard has no test (fixed: case 10)
- r14: (verifier) the 60 s cap on `--scope` has no test (fixed: case 11)
- r15: (verifier) `covers=` other than branch in a certificate, and a stale covers marker, untested (fixed: cases 11 and 10)
- r16: (verifier) `--scope` contract omits its unset environment, and a broken answer reads as a changed one (fixed: doc, and a `local-check --scope:` line naming which)
- r17: (verifier) chrsctl/gx merge claim in a comment carries no WEAK tag (fixed)
- r18: (verifier) the STARVED passage of consumer-repos.md condensed beyond the plan's list (no change: byte bound; the content stands in manager-reference.md § Starved)
- r19: (verifier) the refusal's reason blames `--scope` for an unreadable certificate (fixed: `why:` line, `--scope` named only when asked)
- r20: (verifier) the doc's 60 s omits the shorter local-check bound (fixed)
- r21: (verifier) re-pass over r12-r18's fixes: no merge-blocking defect; its prompt named the re-pass range (no change: the range is the re-pass)
- r22: `c2-run: with every worktree remove failing, the verdict stands` red once in `ci` at load 15 (`FLIP 2`), green alone on this head and on origin/main 5bec3c35, 2026-12-22 (no change: plan selftest-bgsetup-status-flake)
- r23: (verifier) pass over e0a57172..e7d446fd: 3 findings (no change)
- r24: (verifier) r19's test passes without its fix (fixed: case 8, a damaged certificate through `finish`; red on e0a57172's joharness.sh)
- r25: (verifier) `checks_bounded` can report 124 for a command that exited 0; older than this branch, fails closed (wontfix: outside this item, #929)
- r26: (verifier) a RETEST whose marker holds the two valid lines prints no hint why it certifies nothing (no change: the plan's text)
- r27: (verifier) pass over e7d446fd..8846d0eb: 2 findings (no change)
- r28: (verifier) r23 counts 3 findings, 2 listed (fixed: r26 added)
- r29: (verifier) a certificate turning unreadable between two reads of one lap reads as a full one in `checks_scope_holds` (no change: only another process editing this worktree's git dir gets there, and it could as well write a full certificate)

## Blockers

None.

## Where to look

- `joharness.sh:checks_local_check` — reads the marker.
- `joharness.sh:checks_gate` — writes the certificate.
- `joharness.sh:checks_catch_up` — reads it.
