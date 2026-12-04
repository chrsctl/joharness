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
reads `ok`, not `running`. c2-run then counts that case as a second flip
and `c2-run: another case's flip is a flip` reads `FLIP 2`. Make the stub outlive
the reads that expect `running`.

## Scope

- `.agents/harness/selftest.sh` — in the `setup=background` block, give the stub a
  sleep long enough that `session-start` returns and the `status is running` read
  happen while it still runs, and keep the case's later asserts (`status ends ok`,
  run/end counts) valid.

## Assumptions

- A1: the stub sleeps `STUB_SLEEP` (default 3) and the status file is `running` only until it ends — evidence: `.agents/harness/selftest.sh` heredoc `setup.sh` (`sleep "${STUB_SLEEP:-3}"`), `joharness.sh:cmd_setup_background` — confidence: high
- A2 (the failing log in #843 shows only this case beside `FLIP 2`; a slow session-start would also red the `-lt` case, which the 5 s bound makes less likely): the case reads the status after `session-start` returns, with no bound on that gap, so load longer than the stub sleep flips it — evidence: `.agents/harness/selftest.sh` lines `t1="$(date +%s)"` … `expect "status is running"` — confidence: medium (intermittence reported in #843, not reproduced here)
- A3: `session start returns before the stub finishes` asserts `t1 - t0 < 3`, tied to the 3 s sleep — evidence: same block — confidence: high

## Out of scope

- Changing `joharness.sh` launch/status code: the product behaves correctly.
- Other selftest timing cases.

## Acceptance

- `grep -c 'STUB_SLEEP=8' .agents/harness/selftest.sh` — `1` or more (was `0`): the launch call that feeds `status is running` runs the stub for 8 s, set on that `bgjo session-start` call only, never inside `bgjo` (the failing-stub case sets `STUB_SLEEP=0` and must keep it).
- `grep -c -- '-lt 5' .agents/harness/selftest.sh` — `1` or more: the `session start returns before the stub finishes` bound is 5 s, below the 8 s sleep, so the read still lands inside the stub's run with about 3 s margin.
- `timeout 590 .agents/harness/selftest.sh 2>&1 | tail -3` — the totals line ends `0 failed`.
- `./joharness.sh ci` — `ci: pass`.

Without the change the first grep prints `0`, so item 1 fails on base.

## Escape

Answered in the pull request body: Entry (`git log -S'status is running' -- .agents/harness/selftest.sh`), Gate (selftest itself; passed because sleep 3 s is fine unloaded), Route (fixed in this plan).

## Where to look

- `.agents/harness/selftest.sh:bgjo` — runs the stub with env; do NOT set `STUB_SLEEP` inside it (it would override the `STUB_SLEEP=0 STUB_RC=3 … bgjo session-start` caller later in the block); set it at the one session-start call.
- `joharness.sh:cmd_setup_background` — writes the status file the case reads.
- `.agents/harness/selftest/c2-run.sh:c2r_line` — where the flake surfaces as `FLIP 2`.

## Traps

- The foreground `bgjo setup` then waits for the stub: a longer sleep lengthens the run; the foreground `bgjo setup` waits the stub out, so the sleep is 8 s, no more; the `-lt` bound is 5 s, below the sleep.
- Never skip or disable the case to get green.
