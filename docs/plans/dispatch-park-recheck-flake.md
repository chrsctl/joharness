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
no question recheck` and nobody knows why. Find the cause under load, and keep
the failing rows this time. On the way, stop the topic's three clones from
hiding their own failure.

## Scope

- Reproduce first. Only that one assertion failed, so its `still the human's`
  twin passed: the `q-cut` output held both `BLOCKED: the human's` and
  `QUESTION RECHECK —`. Loop `./joharness.sh ci` 10 times with one busy loop
  per CPU beside it, each run to its own log file. Stop early on the first
  red of this case and quote its `FAIL` block with the `got:` lines. A cause in
  the fixture = fix it here. A cause in `joharness.sh` = a `defect:` issue with
  those rows, not a fix here. Not reproduced after 10 = the counts in the pull
  request body, and stop. A different case red = note it there, keep looping.
- `.agents/harness/selftest/dispatch-park.sh`, hardening: the three `git clone`
  calls (`dfshallow`, `qrshallow`, `qrcut`) discard stderr and their exit is
  not read. Run each through `dfstep`; a failure is one `fail` naming the step,
  and that clone's cases are skipped, not run on empty output. Never
  `return 0` there: unrelated cases follow.

## Assumptions

- A1: the clones hide their failure — evidence: `grep -n 'git clone' .agents/harness/selftest/dispatch-park.sh` shows `2>/dev/null` and no exit test on each (clerk, 2026-12-23) — confidence: high
- A2: a failed clone is NOT the reported failure — evidence: `.agents/harness/selftest/dispatch-park.sh:qrhuman`: on empty output the `expect` fails and the `refute` passes, the reverse of the report (verifier, 2026-12-23) — confidence: high
- A3: the failing row was printed and then lost — evidence: `.agents/harness/selftest.sh:refute` prints `must not contain:` and `got:` — confidence: high
- A4: not reproduced so far in 4 runs of the topic on the failing head, 12 on `origin/main` and 2 full `ci` runs, none under deliberate load — evidence: issue 970 — confidence: medium

## Out of scope

- Any change to `joharness.sh:question_recheck` or `joharness.sh:question_rechecks` without a reproduction.
- Retrying a failed case or a failed clone until it passes.

## Acceptance

- With each of the three clones made to fail in turn (a temporary local edit, reverted), the topic prints a FAIL naming that step with git's stderr, and no PASS line for that clone's cases; quoted in the pull request body.
- The pull request body gives the loop's command and its counts, or the failing rows.
- `./joharness.sh ci` — `ci: pass`.

## Where to look

- `.agents/harness/selftest/dispatch-park.sh:dfstep` — the step reporter to reuse.
- `.agents/harness/selftest/dispatch-park.sh:qrhuman` — the two assertions.

## Traps

- Never skip, disable or quarantine a test to get green.
- `docs/plans/blocked-question-has-an-item.md` also edits this topic: a reconcile is expected.
