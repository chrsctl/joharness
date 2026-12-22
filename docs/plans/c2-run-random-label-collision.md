---
plan: c2-run-random-label-collision
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
issue: 926
scope: .agents/harness/selftest/c2-run.sh
---

## Goal

The `c2-run` case for a label that differs between two runs makes the label
differ with `$RANDOM`. The two runs draw separately, so rarely (about 1 in
32768) they draw the same number; the label then matches and the row reads
`FLIP 1` instead of `NO FLIP, 1 unread`. The label must differ between the two
runs every time. Issue 926 saw this case red once without a recorded output,
and this may well not be what it saw: a red there after this plan is a new
report, filed with the case's full output.

## Scope

- `.agents/harness/selftest/c2-run.sh` — stem `random`: in its case label,
  `$RANDOM` becomes `${ROOT}`, still expanded inside the fixture's run, not when
  the fixture is built (the runs sit in different worktrees). Rename the
  `c2r_line` label, whole, to
  `c2-run: a label that differs between the runs is unread`.

## Assumptions

- A1: equal labels give `FLIP 1` — evidence: the fixture built with the stem's
  `$RANDOM` replaced by `7`, then `.agents/scripts/c2-run.sh fx-random main`:
  `FLIP 1`, 2026-12-22 — confidence: high
- A2: with `${ROOT}` the verdict holds — evidence: the same build with
  `${ROOT}`: the fix row reads `PASS MISSING new`, last line
  `NO FLIP, 1 unread`, 2026-12-22 — confidence: high
- A3: this is what issue 926 saw — evidence: none; the output was not kept, and
  155 runs of `c2-run.sh fx-random main`, 6 in parallel on 4 CPUs, all printed
  `NO FLIP, 1 unread` — confidence: low

## Out of scope

- Changing `.agents/scripts/c2-run.sh`: how it matches labels is what the case
  tests.
- The runner case `status is running` that can flip inside a leg: plan
  `selftest-bgsetup-status-flake`.

## Acceptance

- `grep -cF 'run \$RANDOM' .agents/harness/selftest/c2-run.sh` — prints `0`
  (`1` on `origin/main`).
- `./joharness.sh ci` — `ci: pass`, its log holding
  `PASS c2-run: a label that differs between the runs is unread`.
  `selftest/` is canonical-only: no consumer check, nothing ships.
- `./joharness.sh verify` — `0 failed`.

## Where to look

- `.agents/harness/selftest/c2-run.sh:c2r_stem random` — the case definition.
- `.agents/scripts/c2-run.sh:c2_run` — the three runs, one worktree each.

## Traps

- NEVER skip, disable or quarantine a test to get green.
