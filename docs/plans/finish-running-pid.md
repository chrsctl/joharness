---
plan: finish-running-pid
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: 852
scope: joharness.sh, .agents/harness/selftest/checks.sh, .agents/docs/manager-reference.md
---

## Goal

`finish` prints `finish: local-check running (bound N min) — progress: tail -f <log>`
as the local check starts. A saved copy of that line outlives the process (a
container restart), and a manager read one as a live run (chrsctl/gx,
2026-12-05). Put the pid of the running `finish` on the line so a reader can
`kill -0 <pid>` instead of grepping `ps`.

## Scope

- `joharness.sh` — `cmd_finish`'s check-start line (the `CHECKS_NOTE_FD` printf in the local-check runner): `running (pid $$, bound N min)`.
- `.agents/docs/manager-reference.md` — the rule near `progress: tail -f` (a saved `finish: … running` line proves nothing): name the pid and the reader check `ps -o args= -p <pid>` contains `joharness.sh finish` (bare `kill -0` is fooled by a reused pid after a restart).
- `.agents/harness/selftest/checks.sh` — one case, in the `kclcpid` case (the direct `joharness.sh finish &`, not the Ctrl-C case): the pid on the line is the live `finish` process (`kc_fpid`) while it runs, and is dead after it ends.

## Assumptions

- A1: the line is printed in one place — evidence: `grep -n 'running (bound' joharness.sh` (one hit, the `CHECKS_NOTE_FD = 1` block) — confidence: high
- A2: the existing selftest regex `running .* progress: tail -f` still matches the new wording — evidence: `.agents/harness/selftest/checks.sh` (`kc_log=` sed) — confidence: high
- A3: `finish` runs in the main script shell, so `$$` is the pid the selftest holds as `$!` of `joharness.sh finish &` — evidence: joharness.sh `top="$$"` and the existing selftest case "TERM to finish's pid alone takes the check down" — confidence: high

## Out of scope

- Any other wording of the rule (the fast-lane branch finish-attached did that).
- Docs edits beyond the one manager-reference rule.
- Changing the log path, bound, or other `finish` output.

## Acceptance

- `grep -c 'running (pid' joharness.sh` — `1`.
- `bash .agents/harness/selftest/checks.sh 2>&1 | grep -F 'finish names its pid'` — `pass`; with the printf reverted to the old wording the same line reads `fail` (name the case exactly so).
- `grep -c 'ps -o args= -p' .agents/docs/manager-reference.md` — at least `1`.
- Consumer-side check: a consumer's `./joharness.sh finish` with a local-check prints `running (pid N,` — `JOHARNESS_CHECKS=local ./joharness.sh finish 2>&1 | grep -c 'running (pid'` — `1`.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.

## Where to look

- `joharness.sh:CHECKS_NOTE_FD` — the printf at check start.
- `.agents/harness/selftest/checks.sh:kclcpid` — the finish-in-background case with `kc_err`, `kc_log`; extend it.

## Traps

- Selftest must FAIL without the fix (Loop step 5).
- Background commands: `run_in_background`, never `&`/`nohup` in session; the selftest's own `&` is existing and bounded.
- Tree holds still while a verifier lives.
- `.agents/docs/manager-reference.md:progress: tail -f` — the reader rule to update.
