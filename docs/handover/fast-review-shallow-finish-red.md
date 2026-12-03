---
workstream: fast-review-shallow-finish-red
status: in-progress
branch: claude/fast-review-shallow-finish-red
pr: none
plan: fast
issue: none
session: https://claude.ai/code/session_01J1YMK6fNVWZ8VUaMKy92Jr
agent: opus
updated: 2026-12-03
next: Selftest both ways, ci, finish, then retire this file and open the PR
---

## Goal

Three fixes from the gx report (#798, F1-F3) that cost gx managers ~3 h on
2026-12-02/03. `./joharness.sh review` spins for tens of minutes in a shallow
cloud checkout. `finish` runs a 45-90 min local-check after `ci` already
failed. The `finding verdicts` hint prints a form `fb_marker` rejects.

## Decisions

- A shallow root maps nothing in fb_fix_map: its real change is unknown, and
  reading it as the whole tree is what made the walk explode. Blind beats
  everything. Measured in gx: `feedback` 300 s+ (timeout) -> 21 s.
- `review_prior` returns before `fb_collect` on an empty diff: it only ever
  prints files in the diff.
- `checks_gate` skips local-check on any red before it, the shellcheck-SKIPPED
  red included: none of those can certify.
- OUTRUN names the one refusal `checks_catch_up` found (probe mode already
  computed it and dropped it), including "no certificate: only a full green
  finish writes one, never a local-check run alone": gx's orchestrator ordered
  local-check "warm-ups" that could never certify (report #798, F9).
- Every new case sits in `review.sh` or `checks.sh`: the fast lane allows 3
  paths besides this file, and `review.sh` already pinned the old hint.
  `rv_fn` is review.sh's own copy of feedback.sh's `pe_fn`: topics may not
  share a function name, and review runs before feedback.

## Rejected

- Killing the suites when an outer `timeout` stops finish (report F4):
  `checks_bounded` already kills its group on INT/TERM, but only inside
  run_check's subshell, which a signal to finish's pid misses. Forwarding it
  is a design change, not a fast-lane one.

## Review

- r1: `upstream_multi_ids` still read a shallow root as adding every finding in its tree, so `upstream` reported false multi-finding ids (verifier) (fixed: both walks use `shallow_roots_file`; review.sh case)
- r2: the skip message said "ci or verify is red", but a shellcheck-SKIPPED ci also reaches it (verifier) (fixed: "did not pass above")
- r3: no test pinned review_prior's early return on an empty diff (verifier) (fixed: review.sh stubs fb_collect; an empty diff walks nothing, a diff still does)
- r4: gx numbers in comments carried no command (verifier) (fixed: comments name the command, the repo and the date)
- r5: edge review by the author, one pass over the diff (no change)

## Blockers

None.

## Where to look

- `joharness.sh:fb_fix_map` — a shallow root diffs as the whole tree.
- `joharness.sh:review_prior` — runs fb_collect before knowing the diff.
- `joharness.sh:checks_gate` — local-check after `ci: FAILED`.
- `joharness.sh:lint_finding_markers` — the hint text.
