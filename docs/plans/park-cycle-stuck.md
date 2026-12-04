---
plan: park-cycle-stuck
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
issue: 820
scope: joharness.sh, .agents/harness/selftest/dispatch-park.sh, .agents/docs/orchestrated.md, .agents/docs/orchestrator-reference.md
---

## Goal

Issue #820 (consumer report, chrsctl/gx): a `defect:` park on issue #N whose
only naming plan lists the parked item in its own `needs:` prints
`PARKED #N: … waits for a plan naming #N to retire`, though that plan can
never retire first. RESUME and RECHECK never fire; only STUCK (72 h) ends
the wait. Dispatch must read the cycle from git and say so at once, and
`orchestrated.md` must say so.

## Scope

- `joharness.sh` — in `dispatch_defect_state`, where `named` is computed from
  `BASE_ISSUES` (primed by `base_issues_prime`, holds issue numbers only) for
  base plans and from `plan_names_issue` for live branch rows and the unprimed path: a plan naming #N whose `needs:`
  (transitively, over plans on the base or a live branch) includes the
  parked item's plan stem does not count as "a plan naming #N" (`DS_NAMED` becomes 0, so the scope is
  released) and makes the state `STUCK`, tested after the RESUME test and before the 72 h STUCK test, with the line text `PARKED #<n> STUCK — cycle: <plan> needs <stem>`.
  Notified once, like STUCK today.
- `.agents/harness/selftest/dispatch-park.sh` — a case: parked item plan
  `a` blocks on #N; plan `b` has `issue: N`, `needs: a`. Dispatch prints the
  cycle line immediately (park younger than JOHARNESS_DEFECT_FIX_HOURS). The
  case must fail on the unfixed `joharness.sh`.
- `.agents/docs/orchestrator-reference.md` — "`STUCK` and `UNPLANNED` count from the first park": a cycle's STUCK is at once.
- `.agents/docs/orchestrated.md` — the knob table's FIX_HOURS row likewise; the PARKED/RESUME/RECHECK paragraph: one
  sentence for the cycle STUCK, beside the existing "a fix whose `needs:` waits on a held row stays held" lines and the `cmd_dispatch` `dfix_n` closure (prior art; do not contradict).

## Assumptions

- A1: `named` counts any plan whose `issue:` lists #N, cycle or not — evidence: `joharness.sh:plan_names_issue` and the `named=1` assignments before `DS_NAMED` — confidence: high
- A2: the report's candidate 2 (a plan must not take `issue: N` when it needs the parked item) is NOT planned: `issue:` is the only field PLANNED, RESUME and `Closes` read, so prose-only naming reads as unplanned and re-plans — evidence: `.agents/docs/plans.md` `issue`, `orchestrated.md` "A plan naming #<n>" — confidence: high
- A3: `needs:` is readable from git with `gr_field needs` on `<ref>:docs/plans/<stem>.md` — evidence: `gr_field issue` use in `plan_names_issue` — confidence: medium

## Out of scope

- Candidate 2 of #820 (a `plans.md` rule moving `issue:` into prose): breaks PLANNED/RESUME, see A2.
- A `ci` lint rejecting the shape: needs parked-state data `ci` does not have.
- Changing STUCK's 72 h knob or RESUME/RECHECK semantics for acyclic parks.
- The report's other observation (clerk not re-reading post-verdict comments): unmeasured, dropped by the reporter.
- Any `.github`, `joharness.conf` or `.claude/settings.json` edit.

## Acceptance

- `.agents/harness/selftest.sh` — 0 failed, including the new cycle case.
- With the base's `joharness.sh` alone (`git show origin/main:joharness.sh > joharness.sh`, new selftest kept), the new case fails; restore the fixed file after.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed.
- SHIPS: in a consumer after sync, `./joharness.sh dispatch` on a parked item whose only naming plan `needs:` it prints `PARKED #<n> STUCK — cycle:` (the consumer-side check; the selftest case is the same fixture).

## Where to look

- `joharness.sh:plan_names_issue` — the "names #N" reader to extend.
- `joharness.sh:own_defect_park` — sibling check on the same park; model for reading both refs.
- `joharness.sh:cmd_dispatch` — reads DEFECT_STATE, builds the `PARKED #${dn} STUCK` lines, releases the scope.
- `joharness.sh:clerk_park_early` — the second, unprimed caller of `dispatch_defect_state`.
- `.agents/harness/selftest/dispatch-park.sh` — fixtures `dfcommit` and the plan helper.
- `.agents/docs/orchestrated.md` — "a fix whose `needs:` waits on a held row stays held: STUCK tells the human".

## Traps

- `joharness.sh` is protocol code, not a core path; never edit `joharness.conf`, `.github`, `.claude/settings.json`.
- Unreadable plan reads must fail closed: `DS_NAMED` stays `?`, never `0` (existing contract).
- Cycle detection must terminate on `needs:` loops (visited set).
- Other plans touching `joharness.sh` park code: none known; re-check with `/who` before building.
