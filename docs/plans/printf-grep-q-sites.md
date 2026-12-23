---
plan: printf-grep-q-sites
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: 1007
scope: shared:joharness.sh, shared:.agents/harness/selftest.sh, .agents/harness/selftest/printf-grep-q.sh
---

## Goal

A `printf` match must never read as "not found". Under `pipefail`, `printf … | grep -q`
can exit 141 when `grep` quits while `printf` still writes. Plan
retire-outcome-stray-pipe (pull request 994) fixed one site; issue 1007 lists
nine more line numbers, and this plan covers every such site.

## Scope

- `joharness.sh` — every `printf … | grep -q` site (23 lines on 2026-12-23,
  the `printf … | gr_docs | grep -q .` ones included) reads without a pipe into
  `grep -q`: a here-string, or for a filter in the middle a captured
  `[ -n "$(…)" ]`. Each site keeps its true / false answer, negations too.
- The same for the two sites split over two lines, not in the 23: the
  `grep -qE '^release   : …'` match, and the negated
  `printf … | grep -v '^$' |` / `grep -qvE` test on a branch's plan files.
- `.agents/harness/selftest/printf-grep-q.sh`, new topic listed in
  `.agents/harness/selftest.sh` — one check that no such site comes back.

## Assumptions

- A1: the pipe can report failure on a match — evidence: `set -o pipefail; l=$(seq 1 100000); printf '%s\n' "$l" | grep -qxF 1; echo $?` prints 141 (run 2026-12-23) — confidence: high
- A2: `joharness.sh` runs under `pipefail` — evidence: `joharness.sh` line `set -uo pipefail` — confidence: high
- A3: a here-string gives `grep` the same lines as `printf '%s\n'` — evidence: bash appends one newline — confidence: high

## Out of scope

- Pipes into `grep -q` from other producers (`git … |`), e.g. the
  `git … | gr_docs | grep -q .` site: the issue names `printf`.
- Other scripts under `.agents/`: same reason.

## Acceptance

- `grep -cE 'printf .*\| *(gr_docs *\| *)?grep -[a-zA-Z]*q' joharness.sh` — `0`.
- The new selftest check FAILS with a one-line old site put back, and with a
  site split after `|` onto the next line put back.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships to consumers.

## Where to look

- `joharness.sh:retire_outcome_stray` — the fixed form and its comment.
- `.agents/harness/selftest.sh:selftest_first_problems` — the here-string form.

## Traps

- `printf '%s'` with no newline and a here-string differ for a regex that
  matches an empty line. Check each site's pattern.
- A site split over two lines escapes the acceptance grep: read each
  `grep -q` hit too.
- `retire-outcome-odd-paths` also edits `joharness.sh`: other lines, reconcile.
