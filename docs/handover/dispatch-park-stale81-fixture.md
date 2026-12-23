---
workstream: dispatch-park-stale81-fixture
status: review
branch: claude/dispatch-park-stale81-fixture
pr: none
plan: dispatch-park-stale81-fixture
issue: 989
session: https://claude.ai/code/session_01J1YMK5zEHpLBBi7XJ15HRy
agent: sonnet
updated: 2026-12-23
next: Retire and open the pull request
---

## Goal

The dispatch-park case "no RESUME for a stale fast claim a merge swept" never
writes its fixture and still passes (issue 989).

## Decisions

- A1: confirmed — `.agents/harness/selftest.sh` with the `mkdir -p` removed, scratch clone, 2026-12-23: `stale81.md: No such file or directory`.
- A2: confirmed — `JOHARNESS_SELFTEST=always ./joharness.sh ci -v`, 2026-12-23: `5700 passed, 0 failed, 1 skipped`, `ci: pass`, no such line.
- New case without the `mkdir -p` FAILS: `.agents/harness/selftest.sh` in that scratch clone, `5697 passed, 1 failed, 2 skipped`, the one FAIL being it.

## Rejected

## Review

- r1: (verifier) plan acceptance wants the fails-without-mkdir statement here: with the `mkdir -p` removed, "the stale fast claim is on the base before the sweep" FAILS (fixed)
- r2: (verifier) the two totals in Decisions differ by one case and one skip: the runs used different commands, `ci -v` against `.agents/harness/selftest.sh` direct; the verifier's topic-only mutation run gives the same single FAIL (no change)
- r3: `/code-review` high on origin/main...1abd3b1d: no findings (no change)
- r4: a failing fixture command does not red a selftest run; only this fixture is now asserted, a general gate is out of the plan's scope (wontfix: #1002)

## Blockers

None.

## Where to look

- `.agents/harness/selftest/dispatch-park.sh:stale81` — the fixture.
