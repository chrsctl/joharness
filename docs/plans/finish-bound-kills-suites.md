---
plan: finish-bound-kills-suites
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
serves: all
issue: none
scope: shared:joharness.sh, shared:.agents/harness/selftest/checks.sh, shared:.agents/docs/manager-reference.md
---

## Goal

A manager that bounds `finish` with an outer `timeout` below `JOHARNESS_LOCAL_CHECK_MINUTES` kills `joharness.sh` but not the suites under it. In chrsctl/gx on 2026-12-02 an orphaned `timeout -k 30 2760 scripts/crm-all.sh` from a killed `finish` ran beside the next `finish`'s local-check, and both had to be killed (~30 min lost). `finish` also prints nothing until it ends, so a 0-byte log after 30 min looked like a hang. Report: #798, F4. Full report: `git show 1162adc8:docs/research/manager-wall-time-off-the-diff.md`.

## Scope

- `joharness.sh` — a TERM/INT/HUP to `finish`'s own pid reaches the local-check process group `checks_bounded` started, which today traps only inside `run_check`'s subshell. And `checks_local_check` says where its log is as the run starts, on stderr, which `run_check` does not capture.
- `.agents/harness/selftest/checks.sh` — cases: TERM to finish's pid leaves no local-check process alive (a fixture local-check that sleeps and writes its pid); the log path line appears before the check ends.
- `.agents/docs/manager-reference.md` § Waiting on finish — one line: follow the printed log path to tell progress from a hang. The rule to bound `finish` past `JOHARNESS_LOCAL_CHECK_MINUTES` already stands there; the gx manager broke it, so this plan makes breaking it harmless (the group dies with `finish`) rather than restating it.

## Assumptions

- A1: `checks_bounded` puts the check in its own process group and kills it on INT/TERM/HUP only within `run_check`'s `$(…)` subshell — evidence: `joharness.sh:checks_bounded` (`set -m`, `trap … kill -KILL -- "-${pid}"`) and `joharness.sh:run_check` (`out="$(check_call "$@" 2>&1)"`) — confidence: high
- A2: a signal to the `joharness.sh finish` pid does not reach that subshell — evidence: the gx session record in the report (orphan `crm-all.sh` seen in `ps` after an outer `timeout 590` fired) — confidence: medium; the manager reproduces it with a fixture before building
- A3: `run_check` captures stderr too (`2>&1`), so a progress line must bypass it, e.g. by writing to a descriptor opened on the terminal's stderr before the capture — evidence: `joharness.sh:run_check` — confidence: high

## Out of scope

- Streaming local-check's whole output live. One line naming the log is enough; more is noise in every green run.
- Changing `JOHARNESS_LOCAL_CHECK_MINUTES` or any bound's value.

## Acceptance

- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.
- Each new selftest case FAILS on the merge base's `joharness.sh` (swap it in, run `.agents/harness/selftest.sh`, name the red cases in the PR body).
- A fixture `finish` killed by `timeout 5` leaves `kill -0 <fixture pid>` false within the bound's grace.
- Consumer side: after the next harness sync into a consumer, that consumer's `./joharness.sh ci` prints `ci: pass`.

## Where to look

- `joharness.sh:checks_bounded` — the group and its trap.
- `joharness.sh:run_check` — the capture that hides progress.
- `joharness.sh:checks_local_check` — where the log is made.
- `.agents/docs/manager-reference.md:Waiting on finish` — the manager's side.

## Traps

- Never relax a guard that just caught you: fix what made it misread (`.agents/docs/feedback.md`).
- A test for a fix must fail without it (Loop step 5).
- Background commands must be able to finish (Loop step 5): the new trap must not leave a watcher running.
