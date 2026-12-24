---
plan: nonascii-unretired-file
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: 1039
scope: shared:joharness.sh, shared:.agents/harness/selftest/review.sh
---

## Goal

`finish` must tell a branch it has not retired a workstream file whose name is
not ASCII (issue 1039).

## Scope

- `joharness.sh:fin_docs_at` — `-c core.quotePath=false` on its `ls-tree`.
- `.agents/harness/selftest/review.sh` — one case.

## Assumptions

- A1: a pushed branch with `docs/handover/café.md`, `status: done`: `finish`
  prints no `ADDS` line; named `cafe.md` it does — evidence: scratch repo,
  `./joharness.sh finish` at origin/main f20826b4 (2026-12-24) — confidence: high
- A2: `ls-tree` quotes the name and `gr_docs` drops it (no `.md` suffix) —
  evidence: `joharness.sh:fin_docs_at`, `joharness.sh:gr_docs` — confidence: high

## Out of scope

- Other readers of `docs/` names: the issue did not check them. One you see
  drop a non-ASCII name: a `## Review` finding routed to a new issue.
- Printing such names safely: plan `show-infile-text`.

## Acceptance

- New selftest case: the A1 shape — output holds `ADDS     docs/handover/café.md`.
  FAILS without the fix.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships to consumers.

## Escape

- Entry, Gate, Route: answer in the pull request body, each with its command.

## Where to look

- `joharness.sh:fin_docs_at`, `joharness.sh:fin_adds_at`.
- `.agents/harness/selftest/review.sh` — the `ADDS     docs/handover/fin.md` case.

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
