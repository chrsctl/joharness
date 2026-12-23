---
plan: finish-map-pipe
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
issue: 985
scope: shared:joharness.sh, .agents/harness/selftest/map.sh
---

## Goal

`finish` does not fail a branch that broke a `file:symbol` map reference when
the file is large: `git show` into `grep -qF` under `pipefail` reads the
early match as no match, because the writer dies of SIGPIPE. The broken row
is then counted as one the branch did not cause (issue 985).

## Scope

- `joharness.sh:finish_map` — the symbol test reads all of `git show`'s output
  (`grep -F -- "$sym" >/dev/null`, no `-q`), so the writer is never killed.
- `.agents/harness/selftest/map.sh` — case below.

## Assumptions

- A1: the pipe loses the match on a 2 MB file — evidence: the issue's command, run by the clerk 2026-12-23: `match lost 100/100` — confidence: high
- A2: `joharness.sh` runs under `set -uo pipefail` — evidence: `joharness.sh:set -uo pipefail` — confidence: high

## Out of scope

- Other `grep -q` pipes in `joharness.sh`: a lead in the pull request body if one is found, no edit here.

## Acceptance

- New case in `map.sh`: on a branch, an indexed `file:symbol` whose base file
  holds the symbol on line 1 followed by about 2 MB, and the branch removes the
  symbol: `finish`'s `== map` section says `broken  :` for it. It FAILS with
  the old line.
- `JOHARNESS_SELFTEST=always ./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.
- SHIPS: in a synced consumer, `grep -c 'grep -F -- "$sym" >/dev/null' joharness.sh`
  prints 1 and `./joharness.sh ci` passes.

## Escape

Entry, Gate, Route: answer in the PR body (`.agents/docs/plans.md`, Shape).

## Where to look

- `joharness.sh:finish_map` — the `broken*` arm.
- `.agents/harness/selftest/map.sh:map_finish` — the finish cases; `fsym` is the small-file twin.

## Traps

- `fast-lane-merge-ref`, `retire-outcome-stacked-base` and `blocked-question-has-an-item` also edit `joharness.sh`.
- Build the large file in the fixture at run time; commit no large file to this repo.
