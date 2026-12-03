---
plan: red-base-transitive-fix
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
serves: all
issue: none
scope: shared:joharness.sh, .agents/harness/selftest/dispatch-park.sh, shared:.agents/docs/orchestrated.md
---

## Goal

Under `HOLD — red base: #N` dispatch spawns only a plan that names #N. When #N's fix is itself parked on another defect #M, #M's fix plan names #M, not #N, and is held behind the very fix that waits on it. In chrsctl/gx on 2026-12-02 the #2354 fix parked on #2361; #2361's fix (`go-workflows-offered-serial`) was held behind #2354 until a human overrode the hold at 16:02Z; both merged together at 17:40Z. Treat as a fix any plan naming an issue a red-base fix's manager is parked on, transitively. Report: #798, F11. Full report: `git show 1162adc8:docs/research/manager-wall-time-off-the-diff.md`.

## Scope

- `joharness.sh` — the `dfix` loop in `cmd_dispatch`: the fix set is the closure of the red-base issues over "a fix plan's manager is PARKED on #M" (the same park records `dpark` reads); a plan naming any issue in the closure spawns under the hold.
- `.agents/harness/selftest/dispatch-park.sh` — case: red base #A, its fix parked on #B, a plan naming #B → that plan is listed as spawnable under the hold; a plan naming neither stays held.
- `.agents/docs/orchestrated.md` § The one stop — one sentence for the closure.

## Assumptions

- A1: the hold spares only plans `plan_names_issue` matches against the red-base issues — evidence: `joharness.sh:plan_names_issue` and the `dfix` loop in `cmd_dispatch` — confidence: high
- A2: a parked manager's park records the issue it waits on in a form dispatch already reads (`dpark`) — evidence: `joharness.sh:cmd_dispatch` (`dpark`, `dhold`) — confidence: medium

## Out of scope

- Lifting the hold for anything outside the closure.
- Merging co-dependent fixes onto one branch automatically. The closure lets the second fix spawn; merging stays the managers'.

## Acceptance

- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — `0 failed`.
- Each new selftest case FAILS on the merge base's `joharness.sh` (swap it in, run `.agents/harness/selftest.sh`, name the red cases in the PR body).
- Consumer side: after the next harness sync into a consumer, that consumer's `./joharness.sh ci` prints `ci: pass`.

## Where to look

- `joharness.sh:plan_names_issue` — the per-plan test.
- `joharness.sh:cmd_dispatch` — the `dfix` loop and `dhold`.
- `.agents/docs/orchestrated.md:The one stop` — the rule.

## Traps

- Never relax a guard that just caught you: fix what made it misread (`.agents/docs/feedback.md`).
- A test for a fix must fail without it (Loop step 5).
- Don't guard against a closed set by enumerating it: the closure is computed, never listed.
