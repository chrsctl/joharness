---
plan: dispatch-park-stale81-fixture
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
issue: 989
scope: shared:.agents/harness/selftest/dispatch-park.sh
---

## Goal

The `dispatch-park` selftest case "no RESUME for a stale fast claim a merge
swept" never writes its fixture, so it asserts nothing and still passes
(issue 989).

## Scope

- `.agents/harness/selftest/dispatch-park.sh` — create
  `${dfwork}/docs/handover` before the `stale81.md` `printf` (the earlier
  `git rm` removed the directory), and assert the fixture reached the base:
  one case that fails when the claim is not on `origin/main` before the sweep
  merges it away.

## Assumptions

- A1: the `printf` fails for a missing directory — evidence: clerk run of the topic alone, 2026-12-23: `dfxwork/docs/handover/stale81.md: No such file or directory`, then `fatal: pathspec 'docs/handover/stale81.md' did not match any files`, `493 passed, 0 failed` — confidence: high
- A2: with the directory created the existing cases still pass — evidence: same run in a scratch clone with one `mkdir -p` added: `493 passed, 0 failed` — confidence: high

## Out of scope

- `joharness.sh`: the dispatch code is not shown wrong.
- Making `dfcommit` or the runner fatal on a failed fixture command: another change.

## Acceptance

- `JOHARNESS_SELFTEST=always ./joharness.sh ci` — `ci: pass`, and its output holds no `stale81.md: No such file or directory`.
- The new case FAILS with the `mkdir -p` taken out; say so in `## Review`.
- `./joharness.sh verify` — `0 failed`.
- SHIPS: in a synced consumer, `grep -c 'docs/handover/stale81' .agents/harness/selftest/dispatch-park.sh` prints 1 or more.

## Escape

Entry, Gate, Route: answer in the pull request body (`.agents/docs/plans.md`,
Shape). Entry: `git log -S'stale81' -- .agents/harness/selftest/dispatch-park.sh`.

## Where to look

- `.agents/harness/selftest/dispatch-park.sh:stale81` — the fixture.
- `.agents/harness/selftest/dispatch-park.sh:dffast` — the `mkdir -p` pattern, and the `git rm` that empties the directory.

## Traps

- `blocked-question-leftovers` also edits this file.
- Never skip or weaken the case to get green.
