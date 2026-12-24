---
plan: graph-lint-output-escaped
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: 1049
scope: shared:joharness.sh, shared:.agents/harness/selftest/ci-graph-lint.sh
---

## Goal

`ci` must not print workstream or plan text and file names holding bidi or C1
bytes raw (issue 1049). A local-mode `finish` runs `ci`, so the merge gate
prints them too.

## Scope

- `joharness.sh:lint_red`, `joharness.sh:lint_warn` — print the whole message
  as `fast_lane_show "$*"` (`"$*"`: callers pass several arguments, and the
  function reads only `$1`), so every caller is covered.
- `joharness.sh:lint_ship`, `joharness.sh:lint_plans_in_diff` — print each plan
  stem and `scope:` text through `fast_lane_show` too: `ci` prints both for a
  plan on the branch.
- `.agents/harness/selftest/ci-graph-lint.sh` — the cases under Acceptance.

## Assumptions

- A1: `docs/handover/x.md` with `agent: op` followed by U+202E prints the raw
  bytes on the `DEAD ... not one of` line — evidence: scratch clone of
  origin/main bd2de33f, `./joharness.sh ci -v` (2026-12-24) — confidence: high
- A2: no `lint_red` or `lint_warn` call passes a message that needs its own
  newline (`fast_lane_show` turns a newline into `?`) — evidence:
  `joharness.sh:lint_red` callers, not all read — confidence: medium

## Out of scope

- `fast_lane_show`'s character set: plan `gate-output-escaped` changes it.
- Output of any other `ci` stage.

## Acceptance

- New selftest case: `agent:` value holding U+202E — `ci -v` output
  holds no U+202E byte sequence and the `not one of` line shows `?`. FAILS without the
  fix.
- New selftest case: the same for a plan whose file NAME holds U+202E and
  whose `effort:` is invalid, committed on the branch — the graph lint, `plans
  on this branch` and `ship scope` sections hold no such bytes. FAILS without
  the fix.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships: a consumer runs
  `./joharness.sh ci` and sees `?` for such bytes.

## Escape

- Entry, Gate, Route: answer in the pull request body, each with its command.

## Where to look

- `joharness.sh:lint_enum` — the line reproduced.
- `joharness.sh:fast_lane_show` — the guard neighbouring stages use.

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
- Plans `gate-output-escaped`, `docs-names-non-ascii` and `quoted-docs-names`
  also edit `joharness.sh`: a reconcile merge is expected.
