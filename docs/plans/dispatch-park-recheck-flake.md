---
plan: dispatch-park-recheck-flake
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
issue: 970
scope: shared:.agents/harness/selftest/dispatch-park.sh
---

## Goal

`./joharness.sh ci` failed once on `two rechecks past a shallow clone's cut:
no question recheck` and nobody knows why. A fixture step that fails there must
name itself, and the case gets one bounded attempt at reproduction under load.

## Scope

- `.agents/harness/selftest/dispatch-park.sh` — the three `git clone` calls
  (`dfshallow`, `qrshallow`, `qrcut`) discard stderr and their exit is not
  read. Run each so that a failure is one counted FAIL naming the step with
  git's stderr (`dfstep` prints both), and the cases reading that clone do not
  pass on its empty output.
- Then loop under load: at least 3 runs of `./joharness.sh ci` with every CPU
  busy besides. A reproduced failure with a cause in the fixture = fix it here.
  A cause in `joharness.sh` = a `defect:` issue with the failing row, not a fix
  here. Not reproduced = the counts in the pull request body, and stop.

## Assumptions

- A1: the clones hide their failure — evidence: `grep -n 'git clone' .agents/harness/selftest/dispatch-park.sh` shows `2>/dev/null` and no exit test on each (clerk, 2026-12-23) — confidence: high
- A2: a failed `qrcut` clone would redden exactly one of the two assertions, as reported — evidence: `.agents/harness/selftest/dispatch-park.sh:qrhuman` (the `refute` passes on empty output) — confidence: medium; this is a candidate, not the shown cause
- A3: the failing row was printed and then lost, not suppressed — evidence: `.agents/harness/selftest.sh:expect` prints `wanted:` and `got:` — confidence: high

## Out of scope

- Any change to `joharness.sh:question_recheck` or `joharness.sh:question_rechecks` without a reproduction.
- Retrying a failed case or a failed clone until it passes.

## Acceptance

- With `git clone` made to fail for `qrcut` (a temporary local edit, reverted), the topic prints a FAIL naming that step and git's stderr; quoted in the pull request body.
- `./joharness.sh ci` — `ci: pass`, with the run counts under load in the pull request body.
- A consumer's check: `./joharness.sh ci` in a synced consumer is `ci: pass`.

## Where to look

- `.agents/harness/selftest/dispatch-park.sh:dfstep` — the step reporter to reuse.
- `.agents/harness/selftest/dispatch-park.sh:qrhuman` — the two assertions.

## Traps

- Never skip, disable or quarantine a test to get green.
- `docs/plans/blocked-question-has-an-item.md` also edits this topic: a reconcile is expected.
