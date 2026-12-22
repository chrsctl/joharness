---
plan: selftest-first-name-sigpipe
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
issue: 903
scope: shared:.agents/harness/selftest.sh, shared:.agents/harness/selftest/selftest-shards.sh
---

## Goal

`./joharness.sh ci` goes red now and then under load with `first name not
listed: <topic>` for a listed topic (issue 903). The check pipes the topic
list into `grep -q` under `pipefail`: `grep` exits at its match, `printf`
still writing dies of SIGPIPE, and the pipeline reads as "not found". The
answer must not depend on timing.

## Scope

- `.agents/harness/selftest.sh` `selftest_first_problems` — both loops: feed
  `grep` from a here-string, not a pipe
  (`grep -qxF -- "$f" <<<"$list"`, `list` holding the names one per line).
  The second loop's pipe skips a check silently instead of going red.
- `.agents/harness/selftest/selftest-shards.sh` — one case beside the two
  FATAL halves, deterministic: `SELFTEST_TOPICS=(a b <200 names of 1000
  characters>)`, `SELFTEST_CHAINS=("a b")`, `SELFTEST_FIRST=(b)`; expect the
  output of `selftest_first_problems` to be exactly `first name not the first
  topic of its unit: b`. The list is larger than a pipe buffer, so the old
  pipe fails every time: it prints `first name not listed: b` and nothing
  else (measured 2026-12-21, 3 of 3 runs on `7cac4393`; the here-string form
  printed the expected line 3 of 3). Few long names, not many short ones:
  `selftest_units` is quadratic in the count.

## Assumptions

- A1: the only two `| grep -q` pipes in `selftest.sh` are in
  `selftest_first_problems` — evidence: `grep -c '| *grep -q' .agents/harness/selftest.sh` prints 2 — confidence: high
- A2: bash's `printf` of an array can die of SIGPIPE although the whole list
  is small, because it writes in pieces — evidence: 12 parallel 40 s loops of
  the issue's command on 4 cores, 2026-12-21: 10 to 20 failures per about
  6,900 runs each — confidence: high

## Out of scope

- The other `| grep -q` pipes in `joharness.sh` and `.agents/harness/selftest/`:
  same shape, none reported red. No sweep in this plan.
- Removing `pipefail`, a retry, a longer timeout, or a lower job count.

## Acceptance

- `bash -c "grep -c '| *grep -q' .agents/harness/selftest.sh"` — prints `0`.
- The new case fails with the two loops as on `origin/main` and passes with
  the fix: run `./joharness.sh ci` once each way; the red names the case.
- `./joharness.sh ci` — `ci: pass`. Both files are canonical-only
  (`CANONICAL_ONLY` in `.agents/scripts/sync-to-consumer.sh`), so no consumer
  check: nothing here ships.
- `./joharness.sh verify` — `0 failed`.

## Escape

- **Entry** — `git log --reverse -S'| grep -qxF -- "$f"' -- .agents/harness/selftest.sh`
  names the introducing commit (`cb4efd7b` on 2026-12-21); answer with its
  merge.
- **Gate** — the two FATAL-half cases in `selftest-shards.sh` use three short
  names, where the pipe fails too rarely to see.
- **Route** — this repository owns both files; the new case is the gate.

## Where to look

- `.agents/harness/selftest.sh:selftest_first_problems` — the two pipes.
- `.agents/harness/selftest/selftest-shards.sh:The two FATAL halves` — where
  the case goes.
- `.agents/harness/selftest/role.sh:role_line under pipefail` — an earlier
  case for the same class of failure.

## Traps

- NEVER skip, disable or quarantine a test to get green.
- A test for a fix must FAIL without it: a short list does not.
