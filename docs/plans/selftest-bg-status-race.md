---
plan: selftest-bg-status-race
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: 843
scope: .agents/harness/selftest.sh
---

## Goal

`./joharness.sh ci` is intermittently red: the selftest case `status is running`
(setup=background block) reads the stub's status file after the 3 s stub has
already finished under load (c2-run runs four fixture copies in parallel), so it
reads `ok`/`failed`, not `running`. c2-run then counts that case as a second flip
and `c2-run: another case's flip is a flip` reads `FLIP 2`. Make the stub outlive
the reads that expect `running`.

## Scope

- `.agents/harness/selftest.sh` — in the `setup=background` block, give the stub a
  sleep long enough that `session-start` returns and the `status is running` read
  happen while it still runs, and keep the case's later asserts (`status ends ok`,
  run/end counts) valid.

## Assumptions

- A1: the stub sleeps `STUB_SLEEP` (default 3) and the status file is `running` only until it ends — evidence: `.agents/harness/selftest.sh` heredoc `setup.sh` (`sleep "${STUB_SLEEP:-3}"`), `joharness.sh:cmd_setup_background` — confidence: high
- A2: the case reads the status after `session-start` returns, with no bound on that gap, so load longer than the stub sleep flips it — evidence: `.agents/harness/selftest.sh` lines `t1="$(date +%s)"` … `expect "status is running"` — confidence: medium (intermittence reported in #843, not reproduced here)
- A3: `session start returns before the stub finishes` asserts `t1 - t0 < 3`, tied to the 3 s sleep — evidence: same block — confidence: high

## Out of scope

- Changing `joharness.sh` launch/status code: the product behaves correctly.
- Other selftest timing cases.

## Acceptance

- `grep -n 'STUB_SLEEP' .agents/harness/selftest.sh` — the background block sets a sleep above 3 s for the launch (via `STUB_SLEEP` exported to the stub), and its bound `-lt` matches.
- `timeout 560 .agents/harness/selftest.sh` run three times, each — `0 failed`.
- Four selftest runs started in parallel, each logging to its own file under the scratchpad — every log ends `0 failed`.
- `./joharness.sh ci` — `ci: pass`.

## Escape

Answered in the pull request body: Entry (`git log -S'status is running' -- .agents/harness/selftest.sh`), Gate (selftest itself; passed because sleep 3 s is fine unloaded), Route (fixed in this plan).

## Where to look

- `.agents/harness/selftest.sh:bgjo` — runs the stub with env; add `STUB_SLEEP` there or at the call.
- `joharness.sh:cmd_setup_background` — writes the status file the case reads.
- `.agents/harness/selftest/c2-run.sh:c2r_line` — where the flake surfaces as `FLIP 2`.

## Traps

- The foreground `bgjo setup` then waits for the stub: a longer sleep lengthens the run; keep it modest (e.g. 8 s), and keep the `-lt` bound below the sleep.
- Never skip or disable the case to get green.
