---
plan: long-run-declared
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
serves: all
issue: none
scope: joharness.sh, .agents/harness/selftest/dispatch.sh, .claude/commands/manager.md, .agents/docs/manager-reference.md, .agents/docs/orchestrator-reference.md, .agents/docs/orchestrated.md
---

## Goal

Human, 2026-12-05, after two gx managers lost long runs to the
orchestrator's kill: "Both, plus the head re-check". A manager that starts a
run longer than `JOHARNESS_STALL_MINUTES` pushes nothing and reads as stalled.
`web-through-go-front-reds` lost a live-screens re-run that way. And
`web-member-fixture-picture` was interrupted at 19:31:06, 20 s after it
pushed `f77c5fff8`, because the orchestrator acted on a head `dispatch` had
read about 40 s earlier.

## Scope

- `joharness.sh`: `long_run_min`. A claim's `next:` opening `running <N>m:`
  widens its stall window by N (capped at `JOHARNESS_LOCAL_CHECK_MINUTES`) in
  `dispatch` and in the analysis read. Inside the window `dispatch` prints
  `LONG RUN` instead of `STALL?`.
- `.agents/harness/selftest/dispatch.sh`: four cases on `mgr-eta`: inside
  the window, past it, over the cap, and a spelling that widens nothing.
- `.agents/docs/manager-reference.md` § Long run, and a pointer in
  `.claude/commands/manager.md` §3.
- `.agents/docs/orchestrator-reference.md` § KILL and LOOP and § Retired
  stall: fetch the branch and read `get_session` right before
  `interrupt_session`. If either moved, no kill.
- `.agents/docs/orchestrated.md`: the `JOHARNESS_STALL_MINUTES` row names the
  widening.

## Assumptions

- A1: `dispatch` reads the claim's `next:` before the stall test. Evidence:
  `joharness.sh` in-flight loop, `gr_fields status session next pr`.
  Confidence: high.
- A2: the health table reads only the `STALL?` mark, so a `LONG RUN` row
  falls to "RUNNING, under stall: working". Evidence:
  `.claude/commands/orchestrator.md` health table. Confidence: high.

## Out of scope

- A new frontmatter field: `next:` already carries the step, and the
  workstream template stays unchanged.
- The IDLE/PENDING nudge row, which nudges an idle manager whatever its
  push age: unchanged.

## Acceptance

- `./joharness.sh ci`: `ci: pass`, with the four new `dispatch` cases
  green.
- `./joharness.sh verify`: 0 failed.
