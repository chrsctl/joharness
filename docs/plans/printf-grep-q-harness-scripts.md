---
plan: printf-grep-q-harness-scripts
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: none
scope: shared:joharness.sh, shared:.agents/harness/handover-context.sh, shared:.agents/harness/handover-guard.sh, shared:.agents/harness/selftest/printf-grep-q.sh, shared:.agents/harness/selftest/dispatch-park.sh, shared:.agents/harness/selftest/handover-guard.sh, shared:.agents/harness/selftest/pretool-feedback.sh
---

## Goal

A match must never read as "not found" in the harness scripts either. Plan
printf-grep-q-sites (issue 1007) covered `printf … | grep -q` in `joharness.sh`
only. The same race is left where `printf` feeds `grep -q` elsewhere.

## Scope

- `joharness.sh` — the one `git … | gr_docs | grep -q . && continue` site.
  `gr_docs` writes with `printf`, line by line. Capture it: `[ -n "$(…)" ]`.
- `.agents/harness/handover-context.sh`, `.agents/harness/handover-guard.sh`
  and the topics under `.agents/harness/selftest/` — each `printf … | grep -q`
  site reads with a here-string or a captured `[ -n "$(…)" ]`, same answer.
- `.agents/harness/selftest/printf-grep-q.sh` — the check reads every tracked
  `.sh` file, not `joharness.sh` alone. It also finds the shapes it misses:
  a comment holding a quote after a trailing `|`; `{ printf …; } | grep -q`
  over lines; a quoted argument over two lines; `| { grep -q …; }`; a pattern
  with `(` or `|` before `-q`; `| env … grep -q`; `| \grep -q`. Each gets a
  planted case.

## Assumptions

- A1: the pipe can report failure on a match — evidence: `set -o pipefail; l=$(seq 1 100000); printf '%s\n' "$l" | grep -qxF 1; echo $?` prints 141 (run 2026-12-24) — confidence: high
- A2: sites stand in `handover-context.sh` (1), `handover-guard.sh` (3) and three topic files (`dispatch-park.sh`, `handover-guard.sh`,
  `pretool-feedback.sh`) — evidence: `printf_grep_q_sites` run over `git ls-files '*.sh'` (2026-12-24) — confidence: high. Its hits in `printf-grep-q.sh` itself are planted fixtures.

## Out of scope

- Other producers (`git … |`) piped into `grep -q`.

## Acceptance

- `./joharness.sh ci` — `ci: pass`, the widened check included.
- `./joharness.sh verify` — 0 failed.
- A consumer, after its sync: `./joharness.sh session-start` exits 0 with no shell error.

## Where to look

- `.agents/harness/selftest/printf-grep-q.sh:printf_grep_q_sites` — the finder.
- `joharness.sh:dispatch_retired_edges` — the `gr_docs` site.

## Traps

- `selftest/retro.sh` is flagged too, though `git show` feeds its `grep -q`
  (a `printf` sits inside an earlier `$( )`). The finder must pass it.
- A negated assertion can pass today because of the race; a rewrite may turn
  it red. Fix the cause, never the assertion.
- The fixtures in `printf-grep-q.sh` must stay findable and stay out of the
  tree scan.
