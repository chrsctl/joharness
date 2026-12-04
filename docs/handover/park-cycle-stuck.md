---
workstream: park-cycle-stuck
status: in-progress
branch: park-cycle-stuck
pr: none
plan: park-cycle-stuck
issue: 820
session: https://claude.ai/code/session_01J1YMK6reAKWd4jz1DBgoYY
agent: opus
updated: 2026-12-04
next: ci, verify, retire commit, open PR, finish, merge
---

## Goal

Issue #820: a `defect:` park whose only naming plan `needs:` the parked item
waits 72 h for STUCK. Dispatch must see the cycle at once and say so.

## Decisions

- A1: confirmed — `named=1` from `BASE_ISSUES` (numbers only) or `plan_names_issue`, no needs: read.
- A2: confirmed — `issue:` is what PLANNED/RESUME read; candidate 2 not built.
- A3: confirmed — `needs_has` already reads `gr_field needs` from `<rev>:<path>`.
- Parked stem passed as a 7th arg to `dispatch_defect_state`; the analysis caller (clerk-due) passes none: unprimed there, `unk=1`, never a cycle verdict.
- Cycle only when every read succeeded and every namer (base + live rows) is cyclic; one acyclic namer keeps the wait. A namer whose needs: chain is unreadable reads acyclic (fails closed).
- Transitive walk resolves a stem on the base, else a live row, else the namer's own ref; visited set ends loops (`needs_reaches`).
- Measured 2026-12-04: `.agents/harness/selftest.sh` on a copy with the base `joharness.sh` and the new case = `4616 passed, 4 failed` (the 4 cycle asserts); fixed tree = `4620 passed, 0 failed`; `./joharness.sh ci` = `ci: pass`.

- Measured 2026-12-04 after r14-r16: fixed tree `4624 passed, 0 failed`; requirement-edge line removed = `1 failed` (#116 case); live-row cycle loop disabled = `3 failed` (#114, #115 cases).

## Review

- r1: (plan-checker) spawn prompt carried focus points beyond the plan path (wontfix: process only, the plan was still judged whole; next spawn carries the path alone)
- r2: (plan-checker) "DS_NAMED becomes 0, so the scope is released" names the wrong mechanism: STUCK releases on its own, unprimed DS_NAMED is `?` (no change: code sets named 0 when primed, release rides STUCK; cycle needs every read, so unprimed never cycles — Decisions)
- r3: (plan-checker) BASE_ISSUES holds numbers only; which base plan names #N is unknown on the primed path (fixed: the ls-tree walk runs only when named=1 and a stem was passed — rare, memoised by PNI_MEMO)
- r4: (plan-checker) one cyclic namer vs all namers cyclic is ambiguous (fixed: all namers cyclic, Decisions)
- r5: (plan-checker) line text, DEFECT_STATE fields and the "no fix retired" wording undefined for a cycle (fixed: DS_CYCLE global, both STUCK strings carry `cycle: <plan> needs <stem>`)
- r6: (plan-checker) dispatch_defect_state does not receive the parked stem; clerk_park_early unnamed (fixed: 7th arg; clerk_park_early passes none, Decisions)
- r7: (plan-checker) which copy of needs: counts when base and branch both carry a plan (fixed: base first, else a live row, else the namer's ref — ds_plan_at)
- r8: (plan-checker) doc sentence location names two paragraphs (fixed: beside the dfix_n sentence, the one the plan quotes)
- r9: (plan-checker) orchestrator-reference.md:369, the knob row and the state comment say STUCK counts from the first park (fixed: all three name the cycle's at-once STUCK; scope: gains orchestrator-reference.md)
- r10: (plan-checker) fail-before-fix acceptance gives no expected output and an unsafe restore (fixed: run on a copied tree, fix committed first; output recorded in Decisions)
- r11: (plan-checker) SHIPS acceptance not runnable here (no change: it is the consumer-side check, the selftest fixture is the same shape)
- r12: (plan-checker) ci/verify/selftest acceptance names no failure form (no change: `ci: pass` / `0 failed` are the harness's counted lines, as PR813 r9)
- r13: (plan-checker) Where to look anchors dispatch_age_text, misses cmd_dispatch and clerk_park_early (fixed: plan's Where to look)
- r14: (verifier) the live-row half of cycle detection is untested: deleting that loop leaves the topic green (fixed: #114 live cyclic namer, #115 base cyclic beside live acyclic; mutation run named in Decisions)
- r15: (verifier) a fix needing the parked plan's own requirement is a cycle the walk misses (fixed: needs_reaches takes the parked plan's `requirement:`; #116 case)
- r16: (verifier) an unreadable live namer on the primed path is skipped, not counted acyclic: fails open (fixed: unreadable live plan in the cycle loop = acyclic, holds)
- r17: (verifier) clerk_park_early still counts a cyclic namer as planned, against the orchestrated.md sentence (wontfix: that caller is unprimed, `unk=1`, no cycle verdict there by design; the cycle STUCK tells the human in the same dispatch pass, and an early clerk has nothing to plan — the namer exists)

## Blockers

None.

## Where to look

- `joharness.sh:dispatch_defect_state` — where `DS_NAMED` is set.
