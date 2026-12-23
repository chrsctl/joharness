---
plan: retire-outcome-stray-pipe
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
issue: 994
scope: shared:joharness.sh, shared:.agents/harness/selftest/retire-outcome.sh
---

## Goal

`retire_outcome_stray` misses a stray `Outcome:` line in a very large commit
message: `git log` piped into `grep -q` under `pipefail` reads the writer's
SIGPIPE as "no match" (issue 994).

## Scope

- `joharness.sh` — `retire_outcome_stray` reads the message without a pipe
  into `grep -q` (a here-string).
- `.agents/harness/selftest/retire-outcome.sh` — one case: a plan-delete
  commit whose message holds `Outcome: shipped` outside the final paragraph,
  followed by 300 KB of text, is reported as `not in the final trailer
  paragraph`.

## Assumptions

- A1: the pipe loses the match — evidence: clerk run, 2026-12-23, scratch repo, message `s`, `Outcome: x`, 300 KB: piped form lost 50/50, here-string form lost 0/50 — confidence: high
- A2: a stray missed here reads as `no Outcome: trailer`, still red, so only the message is wrong for a first delete; for a later repair commit an older repair is taken instead — evidence: `joharness.sh:lint_retire_outcome` — confidence: medium

## Out of scope

- The other `| grep -q` pipes in `joharness.sh`: not named by the issue.

## Acceptance

- The new case FAILS with the old pipe; say so in `## Review`.
- `JOHARNESS_SELFTEST=always ./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.
- SHIPS: in a synced consumer, `grep -A3 '^retire_outcome_stray()' joharness.sh | grep -c '| *grep'` prints 0.

## Escape

Entry, Gate, Route: answer in the pull request body (`.agents/docs/plans.md`,
Shape). Entry: `git log -S'retire_outcome_stray' -- joharness.sh`.

## Where to look

- `joharness.sh:retire_outcome_stray` — the pipe.
- `.agents/harness/selftest.sh:selftest_first_problems` — the here-string form and why.

## Traps

- `retire-outcome-stacked-base` also edits `joharness.sh` and the same selftest file, and declares that file unmarked: the two do not run in one wave. Merge `origin/main` first if it landed.
- A message passed as an argument can exceed the argument limit: use `git commit -F`.
