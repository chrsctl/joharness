---
plan: serves-read-no-pipe
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
issue: 963
scope: shared:joharness.sh, shared:.agents/harness/selftest/ci-graph-lint.sh
---

## Goal

A plan with a `serves:` key must never read as `serves: all`.
`joharness.sh:lint_serves_norm` pipes the plan into `gr_has_field`, whose awk
exits at the key; under `pipefail` the writer's SIGPIPE turns the negated test
true. A requirement could then be deleted with clauses nobody built.

## Scope

- `joharness.sh:lint_serves_norm` — `gr_has_field serves <<<"$doc"` in place of
  the pipe.
- `.agents/harness/selftest/ci-graph-lint.sh` — beside the `serves:` cases: a
  branch deleting a three-clause requirement whose one plan says `serves: 1`
  and is over 1 MiB of text is red for the unserved clauses.

## Assumptions

- A1: the pipe answers "no key" for a large plan that has one — evidence: `gr_has_field` run 100 times on a doc with `serves: 2`, mawk 1.3.4, clerk 2026-12-23: 0 wrong at 206910 bytes, 100 wrong at 528911 bytes — confidence: high
- A2: no real plan is that large, so the failure needs a race or a large file — evidence: none taken at plan sizes — confidence: medium

## Out of scope

- Other pipes into early-exiting readers: none measured here.
- `docs/plans/release-done-pipe.md`'s five `grep -q` sites.

## Acceptance

- The new case FAILS with the `joharness.sh` change reverted, passes with it.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.
- A consumer's check: `./joharness.sh ci` in a synced consumer is `ci: pass`.

## Where to look

- `joharness.sh:lint_serves_norm` — the pipe.
- `joharness.sh:gr_has_field` — the early exit.
- `joharness.sh:lint_req_deleted` — the caller that reds.
- `.agents/harness/selftest/ci-graph-lint.sh:serves-one` — the fixture to copy.

## Traps

- Never skip or weaken a test to get green.
- A 1 MiB fixture argument on a command line fails: write it with redirection.
- `docs/plans/release-done-pipe.md`, `docs/plans/sweep-skips-abandoned-branches.md`,
  `docs/plans/blocked-question-has-an-item.md` and
  `docs/plans/human-stop-keeps-fleet-off.md` also edit `joharness.sh`: a
  reconcile is expected.
