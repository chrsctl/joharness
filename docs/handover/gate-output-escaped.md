---
workstream: gate-output-escaped
status: in-progress
branch: claude/gate-output-escaped
pr: none
plan: gate-output-escaped
issue: 1050
session: https://claude.ai/code/session_01J1YMK68UsvReS5YNyhQh9V
agent: sonnet
updated: 2026-12-24
next: ci running on a4e9378d; when green: retire commit, finish, open PR (Closes 1050), merge
---

## Goal

Bidi and C1 bytes still reach the terminal through local-mode `finish` paths,
`feedback` text and paths, and a lone C1 byte in `fast_lane_show` (issue 1050).

## Decisions

- A1: confirmed — the review.sh lone-byte case fails on merge-base `joharness.sh`.
- A2: confirmed — `fb_report_path` printed `$line` unfiltered (read).
- A3: confirmed — the checks.sh UNCOMMITTED case fails on merge-base `joharness.sh`.
- Also escaped: the catch-up refusal reasons and the hot-spot paths, which
  print file names too (Goal: `finish` paths, `feedback` paths).
- `fb_show` skips the guard for printable ASCII: two guard calls a finding
  took `feedback joharness.sh` from 2.6 s to 3.5 s (`time`, 2026-12-24); with
  the skip 2.9 s against 2.8 s on origin/main.

## Rejected

## Review

- r1: (verifier) /code-review: the new `feedback` finding cases used a name git quoted, red and never reaching the changed line (fixed: ASCII name; bidi name only for header and hot spots)
- r2: (verifier) an existing hook case expected a raw form feed to reach the envelope; `ci` red (fixed: hook case asserts `?`, the JSON encoder gets its form feed from a stub)
- r3: (verifier) catch-up, OUTRUN and RESUME reasons print file names raw (fixed: through `fast_lane_show`)
- r4: (verifier) /code-review: a CRLF or tabbed finding gained `?` (fixed: CR dropped, tab as space; case in feedback.sh)
- r5: (verifier) /code-review: `feedback` hot spots print paths raw (fixed: `fb_show`)
- r6: (verifier) /code-review: `feedback <path>` slower by two guard calls a finding (fixed: `fb_show`)
- r7: (verifier) /code-review: `feedback` finds nothing for a non-ASCII name (no change: #1047, merged in here, sets `core.quotePath=false` for every git call)
- r8: (verifier) the two `first <path>` lines had no case (fixed: RETEST case in checks.sh; the RESUME line makes the same call, no own case)
- r9: /code-review and (verifier): workstream file not updated with the code (fixed)
- r13: (verifier) pass over 4f0f1bd2..772a7d65: 3 findings (no change)
- r10: (verifier) re-pass over 4f0f1bd2..772a7d65: a folded CRLF finding kept inner CRs, printed `?` (fixed: every CR dropped; case)
- r11: (verifier) the reason call sites had no case (fixed: escaped where the path enters `reason`, two sites; stray-path case in checks.sh. The quoted-path reason shares the call, no own case)
- r12: (verifier) the stub hook case did not check for raw controls (fixed)
- r14: (verifier) pass over 772a7d65..a4e9378d: 0 findings (no change)

## Blockers

None.

## Where to look

- `joharness.sh:fast_lane_show` — the one guard.
