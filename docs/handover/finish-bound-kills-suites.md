---
workstream: finish-bound-kills-suites
status: in-progress
branch: claude/finish-bound-kills-suites
pr: none
plan: finish-bound-kills-suites
issue: none
session: https://claude.ai/code/session_01J1YMK31gkmfv39dtTmYHHs
agent: opus
updated: 2026-12-03
next: Selftest re-run and verifier pending; record findings in ## Review, then red-on-base run and finish
---

## Goal

A signal to `finish` must kill the local-check process group under it, and
`finish` must name the local-check log as the run starts, so an outer bound
leaves no orphaned suite and a silent log is not mistaken for a hang.

## Decisions

- A1: confirmed — `checks_bounded` sets the trap inside `run_check`'s `$(…)`; fixture TERM to finish's pid alone (scratch repro, 2026-12-03) left the check's `sleep 60` alive on origin/main.
- A2: confirmed for a signal to the pid alone (`timeout --foreground`, a tool's kill); refuted for plain `timeout(1)`, which signals its whole group, so the subshell's trap fires. The gx orphan was a second path: the check's own `timeout -k 30 2760 …` calls setpgid, so the group KILL misses it — reproduced with `timeout -k 5 60 sleep 60` inside the fixture check under an outer `timeout 40` finish.
- A3: confirmed — and a trap in finish's main shell cannot help: bash defers it until the `$(…)` returns (measured: TERM at 1s ran the trap at 10s). So the watcher in `checks_bounded` polls `$$` (finish's pid in every subshell) each second, and every kill takes the group plus a `ps -A -o pid= -o ppid=` descendant snapshot read before the first signal.
- Log line goes to fd 8, opened on finish's stderr in `cmd_finish` before any capture; `CHECKS_NOTE_FD` gates it so other callers never write to a closed fd.

## Rejected

- Trap INT/TERM/HUP in `cmd_finish`: deferred by bash until the command substitution ends — the whole bound.
- `setsid` + kill by session: no `setsid(1)` on macOS.

## Review

- r1: placeholder, replaced at review (no change)

## Blockers

None.

## Where to look

- `joharness.sh:checks_bounded` — the group and its trap.
- `joharness.sh:run_check` — the capture that hides progress.
