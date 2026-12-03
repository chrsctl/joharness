---
plan: block-reason-check-bound
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
serves: all
issue: none
scope: shared:.claude/commands/manager.md, shared:.agents/docs/manager-reference.md, shared:.agents/harness/selftest/orchestrated.sh
---

## Goal

When local-check runs past `JOHARNESS_LOCAL_CHECK_MINUTES` with no red, the only move is a human raising the knob, and no block reason names that. In chrsctl/gx (#2350, 2026-12-02) two `finish` runs ended `local-check: FAILED — timeout after 5400s` with 16 to 17 suites green and 0 red; the manager wrote `next: local-check-bound:`, which `block_reason_ok` refuses, then `hardware:`, whose meaning (`manager.md` §3) is "the environment truly lacks the tool". The knob lives in `joharness.conf`, a core path, so the existing `core path:` reason with a `human/<stem>` pull request carrying the measured run time fits. Say so. Report: #798, F6. Full report: `git show 1162adc8:docs/research/manager-wall-time-off-the-diff.md`.

## Scope

- `.claude/commands/manager.md` §3 — one sentence: a local-check timeout with no red is `core path:` — open a `human/<stem>` pull request raising `JOHARNESS_LOCAL_CHECK_MINUTES` in `joharness.conf`, its body quoting the elapsed seconds and the last suite reached; block `core path: waiting on #<N>: …`.
- `.agents/docs/manager-reference.md` — the same case under the section that covers a human remainder, with the evidence the pull request must carry.
- `.agents/harness/selftest/orchestrated.sh` — the spelling case.

## Assumptions

- A1: `block_reason_ok` accepts `core path:` — evidence: `joharness.sh:block_reason_ok` — confidence: high
- A2: `joharness.conf` is a core path — evidence: `./joharness.sh protocol-paths` prints `joharness.conf` — confidence: high
- A3: the knob is read from `joharness.conf` — evidence: `joharness.sh:num_knob` and `grep -n JOHARNESS_LOCAL_CHECK_MINUTES joharness.sh` — confidence: high

## Out of scope

- A new block reason in `block_reason_ok`. `core path:` already carries this; a second spelling would split dispatch's reading.
- Changing the knob's default.

## Acceptance

- A new spelling case in `.agents/harness/selftest/orchestrated.sh` pins the added sentence, and fails on the merge base (name it in the PR body).
- `./joharness.sh ci` — `ci: pass` .
- `grep -n "JOHARNESS_LOCAL_CHECK_MINUTES" .claude/commands/manager.md` — one hit in §3.
- Consumer side: after the next harness sync into a consumer, that consumer's `./joharness.sh ci` prints `ci: pass`.

## Where to look

- `joharness.sh:block_reason_ok` — the accepted reasons.
- `.claude/commands/manager.md:The contract with the orchestrator` — §3.
- `.agents/docs/manager-reference.md:Human remainder` — how a core-path edit reaches a human.

## Traps

- No commit to a core path outside a `human/<stem>` branch (Loop step 2): the plan writes the rule, never the conf.
