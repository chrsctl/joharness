---
plan: checks-bounded-lost-stop
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
issue: 929, 921
scope: shared:joharness.sh, shared:.agents/harness/selftest/checks.sh
---

## Goal

`joharness.sh:checks_bounded` can report a command that exited 0 as timed out,
after waiting out the whole bound (issue 929; `local-check`'s default bound is
30 min). It stops its watcher with one TERM. A watcher that has only just been
forked still holds the parent's trap, so bash takes the signal and then drops
it: the watcher sleeps to the bound and sets the timeout mark. Issue 921 (the
`checks` topic stopped at its 1800 s unit limit, fixture `finish` processes
about 1756 s old) reads as the same defect. A command that ended in time must
return its own status whether or not the signal arrives: at once when it does,
within about a second (one watcher tick) when it does not.

## Scope

- `joharness.sh` `checks_bounded` — a stop the watcher cannot miss, beside the
  TERM: a done file.
  - `done_f="${mark}.done"` (`done` is a shell word).
  - Once `wait "$pid"` returns and `$mark` does not exist: create `done_f`,
    then TERM the watcher as today (keep the TERM: it is what makes the normal
    call return without waiting a second).
  - The watcher's loop also ends when `done_f` exists. After the loop, `done_f`
    present = remove it and exit 0, before `: >"$mark"`.
  - The `INT TERM HUP` trap, only when `$w` is set, creates `done_f` before its
    TERM of the watcher, so an abort cannot leave the watcher sleeping. It
    removes it only when the watcher is already dead (a signal to the whole
    group ends it first): a watcher that missed the TERM still needs it.
  - The watcher's own TERM trap also does `rm -f "$done_f"`. Without this every
    abort leaves a `.done` file behind: the aborting shell exits before it can
    remove one.
  - `done_f` is removed after `wait "$w"`.
- `.agents/harness/selftest/checks.sh` — one deterministic case beside the
  `checks_scope_holds` cases, on a sourced copy without `main`. Shell function
  `kill` swallows exactly `kill -TERM "$w"` (two arguments, the second equal to
  `${w:-}`), appends `dropped stop` to a marker file, and passes every other
  call to `command kill`. A file, not stderr: the call site's `2>/dev/null`
  covers the function too. Then `checks_bounded 5 <log> true`. Expect status 0,
  the marker file holding the line (a renamed variable must red the case, not
  pass it), and under 4 s elapsed.
- `.agents/harness/selftest/checks.sh` — one abort case: a `bash` of its own on
  the same copy, with `TMPDIR` set to a fresh directory, runs
  `checks_bounded 20 <log> bash -c 'echo >"$1"; exec sleep 30' _ <ready>` in
  the background; poll up to 30 s for the `<ready>` file, send it TERM, `wait`
  for it, give the watcher 3 s. Expect the `wait` status to be 130 (the trap's
  own exit; a shell that died before the trap was set reads 143) and no
  `*.done` file in that directory. It guards the new file: it passes on
  `origin/main` too. Beside it, the same abort by TERM and by HUP to the whole
  process group, and one whose stop of the watcher is dropped.

## Assumptions

- A1: the stop is lost because the forked watcher inherits the function's TERM
  trap until bash resets it — evidence: on bash 5.2.21, 4 CPUs, 2026-12-22, a
  subshell that installs a TERM trap and sleeps 1 s was sent TERM right after
  the fork: with a TERM trap in the parent the signal was lost 3 times in 55
  forks; without one, 0 times in 400, one sequential loop. The rate moves with
  load: a verifier's variant lost 0 of 400 in one idle loop, and in 12 parallel
  loops of 400 lost 13 of 4800 with the parent trap, 0 of 4800 without. Re-take
  it under parallel load before refuting — confidence: high
- A2: with the stop dropped, the call returns 124 after the whole bound —
  evidence: the `kill` function above around `checks_bounded 5 <log> true` on
  `origin/main` 024b989f, writing to a marker file, left `dropped stop` there
  and returned `rc=124 el=5`, 2026-12-22 — confidence: high
- A3: the race fires unaided — evidence: 12 parallel loops of
  `checks_bounded 2 <log> true`, 250 calls each, on the same head: 11 of 3000
  returned 124 — confidence: high
- A4: issue 921 is this defect: the `checks` fixtures run `local-check` under
  the default 30 min bound (`joharness.sh:JOHARNESS_LOCAL_CHECK_MINUTES`),
  equal to `.agents/harness/selftest.sh:selftest_unit_seconds` — evidence: code
  reading and the ages in the issue; not reproduced inside the suite —
  confidence: medium

## Out of scope

- A longer or shorter bound, a longer unit limit, a retry of the check.
- A command that ends in the same second the bound passes: it reads as a
  timeout today and may keep doing so.
- Replacing the watcher with `timeout(1)` (macOS lacks it).

## Acceptance

- The dropped-stop case fails with `joharness.sh` as on `origin/main` (status
  124) and passes with the change: run `./joharness.sh ci` once each way; the
  red names the case.
- The abort case is red with the change in place but `rm -f "$done_f"` taken out
  of the watcher's TERM trap (`./joharness.sh ci` once), green with it back.
- The A3 loop on the fixed head: source `joharness.sh` without its last line,
  `set +eu`, 12 parallel loops of 250 `checks_bounded 2 <log> true`, each loop
  cut at 45 s — 3000 calls counted, 0 non-zero. Fewer calls = a cut or unstarted
  loop, not a pass.
- `./joharness.sh ci` — `ci: pass` (red: `ci: FAIL (…)`). It SHIPS: `joharness.sh` reaches consumers,
  and a consumer runs `ci` after its sync.
- `./joharness.sh verify` — `0 failed`; any other count is red.

## Escape

- **Entry** — `git log --reverse -S'[ -e "$mark" ] || kill -TERM "$w"' -- joharness.sh`
  names `7e652ac3` (a commit of 2026-10-23, merged by `bf5b9bfe`, PR #563);
  confirm and answer with the merge.
- **Gate** — the bound cases in `checks.sh` assert that an over-long check is
  stopped; none asserts that a short check's watcher stops.
- **Route** — this repository owns both files; the dropped-stop case is the gate.

## Where to look

- `joharness.sh:checks_bounded` — the trap, the watcher, the two stops.
- `joharness.sh:checks_local_check` — the 30 min caller.
- `joharness.sh:checks_scope_holds` — the 60 s caller.
- `.agents/harness/selftest/checks.sh:kb_holds` — the sourced-copy pattern.

## Traps

- NEVER skip, disable or quarantine a test to get green.
- This is the merge gate's runner: a timeout must still read 124, and the
  cases for TERM, KILL, Ctrl-C and a dead `finish` in `checks.sh` stay green.
- A test for a fix must FAIL without it: the stress loop alone is chance.
- Other queued plans also edit `joharness.sh`. A reconcile merge is expected.
