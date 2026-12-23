---
plan: run-check-report-no-pipe
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
issue: 972
scope: shared:joharness.sh, shared:.agents/harness/selftest/ci-output.sh
---

## Goal

A passing check whose output carries a branch report must print that report,
whatever its size. Today `joharness.sh:run_check` pipes the output into
`grep -qE` under `pipefail`: an early match in a large output kills the writer
(SIGPIPE), the pipeline reads as no match, and the report is silently dropped
(issue #972; 100/100 dropped at `origin/main` f68a8e45).

## Scope

- `joharness.sh` — `run_check`: match the report patterns with no pipe (a
  here-string, `grep -qE '<patterns>' <<<"$out"`). Patterns unchanged.
- `.agents/harness/selftest/ci-output.sh` — one case: `run_check`, extracted
  from `joharness.sh` and run under `set -uo pipefail` with a stubbed
  `check_call` that prints `shallow history` then 200000 bytes and returns 0,
  prints the report every time (repeat at least 20 times).

## Assumptions

- A1: the output exceeding the pipe buffer is what loses the match — evidence:
  issue #972's command, `report dropped 100/100` on `origin/main` f68a8e45 —
  confidence: high
- A2: no real check is known to print that much — evidence: not measured in
  the issue or here — confidence: low (the fix does not depend on it)

## Out of scope

- The other `grep -q` pipes in `joharness.sh`. Each needs its own look at
  whether its input can be large; not this issue's ask.
- Changing which patterns make a passing check print.

## Acceptance

- `bash -c 'set -uo pipefail; eval "$(sed -n "/^run_check() {/,/^}/p" joharness.sh)"; CHECK_VERBOSE=0; CHECK_SKIPPED=0; CHECK_UNMEASURED=0; CHECK_FAILS=0; check_call() { echo "shallow history"; head -c 200000 /dev/zero | tr "\0" x | fold; return 0; }; m=0; for i in $(seq 100); do [ -n "$(run_check probe x)" ] || m=$((m+1)); done; echo "report dropped $m/100"'` — `report dropped 0/100`.
- The new selftest case FAILS with the old `run_check` and passes with the new.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.
- SHIPS: in a consumer after sync, the first command above — `report dropped
  0/100` (run after the merge; not a gate on the pull request).

## Escape

Entry, Gate, Route: answer in the pull request body, each with its command
(`.agents/docs/plans.md`, Shape).

## Where to look

- `joharness.sh:run_check` — the pipe.
- `.agents/harness/selftest/ci-output.sh:coci` — the quiet-output cases.

## Traps

- A test for a fix must FAIL without it.
- `joharness.sh` is also in the scope of `retire-outcome-merge-ref` and other
  queued plans: a reconcile merge is expected.
