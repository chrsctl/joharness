---
plan: selftest-fixture-failure-reds
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
issue: 1002
scope: none
---

## Goal

A selftest fixture command that fails outside `expect` / `refute` does not turn
the run red, so a case whose fixture was never written still passes (issue
1002). Pull request 1003 asserts the one fixture found; the general gate is
open.

## Scope

- `.agents/harness/selftest.sh` — a failed fixture command makes the run red:
  a `FAIL` line naming the topic, counted, listed in the summary. Today only
  `pass`, `fail`, `expect`, `refute` and a unit that dies are counted.
- Settle the mechanism FIRST, by measuring, and record it in the workstream
  file. Two candidates: (a) a topic whose output (`<out>/<topic>.out`, stderr
  included) holds a line that is no assertion, step or indented detail line
  fails; (b) an `ERR` trap with `set -E` inside `selftest_unit` that records
  the failing command. Count what each fires on across the whole suite
  unchanged; take the one with the fewest intended failures to silence that
  still catches both failures in Acceptance and one that prints nothing
  (`2>/dev/null`). (b) as written also fires on
  `out="$(cmd)"; rc=$?` with a failing `cmd`, a common shape in the topics: it
  needs an exemption for that (it fires inside the substitution and on the
  assignment: exempt both, any `$( )` and an assignment-only command) before it
  is counted.
- Topic files under `.agents/harness/selftest/` — only the lines the gate
  fires on. A real broken fixture found this way is fixed, never silenced.
  Which files is unknown until measured, hence `scope: none`.
- The gate covers the cases `selftest.sh` runs inline, outside
  `selftest_unit`, too, the shared `$work` fixture below them included: a
  failing fixture command there is red the same way.
- `.agents/harness/selftest/selftest-shards.sh` — the cases below.

## Assumptions

- A1: the runner runs `set -uo pipefail` with no `-e`, and `selftest_unit` sources topics with output to a file and counts only the helpers — evidence: `.agents/harness/selftest.sh:selftest_unit` — confidence: high
- A2: with the `mkdir -p` of the stale81 fixture removed the `printf` and `git rm` errors print and the case still passes — evidence: issue 1002, 2026-12-23, not re-run by the clerk — confidence: medium
- A3: the number of intended non-zero commands in topics is unknown — evidence: none, not measured — confidence: low

## Out of scope

- `set -e` over the runner: cases expect failing commands.
- Assertions added fixture by fixture: the gate is the general one.

## Acceptance

- New case in `selftest-shards.sh`: a fixture topic that redirects a `printf`
  into a missing directory, then passes: the run exits non-zero and its
  `FAIL lines by topic:` block names that topic. FAILS without the change.
- New case: the same for `git rm` of a path that does not exist.
- New case: a topic whose only non-zero command is inside `if`, or captured
  (stderr too) into the string an `expect` reads, stays green. Green
  without the change as well: a guard beside the cases above.
- New case: a silent failure (`2>/dev/null`) is red.
- New case: a failure planted in the runner itself, outside any unit, is red.
- No case is removed or skipped: the pass count is at least `origin/main`'s
  plus the new assertions, the skip count is no higher, and
  `git diff origin/main -- .agents/harness/selftest.sh .agents/harness/selftest`
  loses no `expect`, `refute` or `pass` call on net. Put both runs' counts in the
  pull request body.
- `JOHARNESS_SELFTEST=always ./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.

## Where to look

- `.agents/harness/selftest.sh:selftest_unit`, `:selftest_shards`, `:selftest_report`.
- `.agents/harness/selftest/selftest-shards.sh:st_run` — the runner over fixture topics.
- `.agents/harness/selftest/dispatch-park.sh:stale81` — the fixture that showed it.

## Traps

- Never skip, disable or quarantine a test to get green.
- `stacked-base-plans-and-review`, `retire-outcome-stacked-base` and
  `retire-outcome-stray-pipe`, `blocked-question-leftovers` and
  `dispatch-park-beside-case-tie` edit topic files under the same tree; merge
  `origin/main` first.
- `selftest-shards.sh` asserts that serial and parallel runs print the same.
