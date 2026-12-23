---
plan: release-done-pipe
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
issue: 939
scope: shared:joharness.sh, shared:.agents/harness/selftest/release.sh
---

## Goal

A branch holding code must never read as a releasable `done, no pull request`
claim. `joharness.sh:release_done_only` decides it with
`! printf … | grep -qv …` under `pipefail`: `grep -q` exits at the first code
path, `printf` dies of SIGPIPE, and `!` turns that into "handover files only".
`release` then writes `status: abandoned` on a branch with real work.

## Scope

- `joharness.sh:release_done_only` — read the path list from a here-string
  (`grep -qv '^docs/handover/' <<<"$paths"`), never a pipe.
- `joharness.sh` — the four other negated pipes into `grep -q`, same wrong
  direction: the graph lint's `rrefs` test, the retro ledger's `gone` test,
  the clerk twin check's `! … grep -qxF -- "$cur"` and curate declutter's
  `reqseen` test. `grep -n '! printf.*| grep -q' joharness.sh` lists all five
  sites. Same here-string form, `! grep -q … <<<"$var"`, never another pipe.
- `.agents/harness/selftest/release.sh` — one case: a done claim whose branch
  diff is one code path sorting first (`aaa/a`) plus enough long
  `docs/handover/` paths to make 200 KiB of path text or more is NOT listed
  as `done, no pull request`. Near 64 KiB the unfixed pipe usually answers
  right. Filler files are `.txt`, never `.md` (each `.md` there reads as a
  claim); one real `.md` claim. Place the case late in the file or delete its
  branch after it: the fixture repo is shared.

## Assumptions

- A1: the pipe answers "handover only" for a list with a code path once the text passes the pipe buffer — evidence: `bash -c 'set -uo pipefail; p=$(echo src/a; for i in $(seq 20000); do echo docs/handover/x$i.md; done); ! printf "%s\n" "$p" | grep -qv "^docs/handover/" && echo wrong'` prints `wrong` (clerk, 2026-12-23) — confidence: high
- A2: shorter lists lose the same race now and then, under load — evidence: issue 939 (13 of about 37,700 runs, not re-taken) — confidence: medium

## Out of scope

- The `| grep -q` pipes that are not negated: they can lose a match the same
  way, but no failure of one is measured (issue 939's words).
- Any change to what `release` lists or writes otherwise.

## Acceptance

- `grep -c '! printf.*| grep -q' joharness.sh` — `0`, and the diff of each of
  the five sites is a here-string.
- The new case in `release.sh` FAILS with the `joharness.sh` change reverted,
  passes with it.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.
- A consumer's check: `./joharness.sh ci` in a synced consumer is `ci: pass`.

## Escape

Entry, Gate, Route: answer in the pull request body
(`.agents/docs/plans.md`, Shape).

## Where to look

- `joharness.sh:release_done_only` — the pipe.
- `joharness.sh:release_stale_rows` — its caller.
- `.agents/harness/selftest/release.sh:mgr-donework` — the done-claim fixture to copy.

## Traps

- Never skip or weaken a test to get green.
- A generated path past `NAME_MAX` fails the fixture: many files, not long names.
- `docs/plans/checks-bounded-lost-stop.md` also edits `joharness.sh`: a reconcile is expected.
