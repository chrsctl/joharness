---
plan: shard-double-worker
urgency: urgent
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: 863
scope: .agents/harness/selftest.sh, .agents/harness/selftest/selftest-shards.sh
---

## Goal

#863: on CI the `dispatch` unit (index 26) ran twice at once in one shard
(`shards/u26.tmp`): `remote origin already exists`, `index.lock: File exists`,
interleaved output, 147 FAILs. Make a unit's shard directory exclusive to one
runner of that unit, whatever started the second one, so a double start can
never corrupt a run.

## Scope

- `.agents/harness/selftest.sh` — `selftest_unit`: the shard directory itself
  (`u<n>.tmp`, made with plain `mkdir`) is the ownership gate; a second start of
  the same unit returns before it opens any file of the unit.
- `.agents/harness/selftest/selftest-shards.sh` — a case that starts one unit
  twice and asserts the second touches nothing.

## Assumptions

- A1: the claim in `selftest_worker` (`mkdir u<i>.claim`) never double-claims
  in a local run — evidence: a 4-worker run printing every `selftest_unit` start
  with its out dir, 68 units, no (out dir, index) pair twice — confidence: high
- A2: the CI double start has a cause outside `selftest_worker`'s claim, not
  found; the log shows it (CI job 146120818399: `remote origin already exists`
  at the unit's start, one `== joharness.sh dispatch` header) — confidence: medium
- A3: `selftest_unit` opens `u<n>.log` and `<topic>.out` with `>` before any
  exclusivity check, so a second start truncates the first's files —
  evidence: `.agents/harness/selftest.sh:selftest_unit` — confidence: high

## Out of scope

- Finding the CI-only trigger beyond the evidence above; the fix does not
  depend on it. Reported on #863 instead.
- Changing the worker claim, the unit list, chains or `SELFTEST_FIRST`.
- PR #862 and its branch.

## Acceptance

- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.
- The new `selftest-shards` case fails on `origin/main`'s `selftest.sh`, passes here.

## Where to look

- `.agents/harness/selftest.sh:selftest_unit` — where the shard directory is made.
- `.agents/harness/selftest/selftest-shards.sh:st_run` — fixture runner.

## Traps

- Never skip or weaken a test to get green.
- Do not touch core paths.
