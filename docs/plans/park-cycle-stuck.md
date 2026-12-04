---
plan: park-cycle-stuck
urgency: normal
agent: opus
effort: high
needs: none
requirement: none
issue: 820
scope: joharness.sh, .agents/harness/selftest/dispatch-park.sh, .agents/docs/orchestrated.md, .agents/docs/plans.md
---

## Goal

Issue #820 (consumer report, chrsctl/gx): a `defect:` park on issue #N whose
only naming plan lists the parked item in its own `needs:` prints
`PARKED #N: … waits for a plan naming #N to retire`, though that plan can
never retire first. RESUME and RECHECK never fire; only STUCK (72 h) ends
the wait. Dispatch must read the cycle from git and say so at once, and
`plans.md` must forbid the shape.

## Scope

- `joharness.sh` — in the park reader (`ds_state` region, where `named` is
  computed from `plan_names_issue`): a plan naming #N whose `needs:`
  (transitively, over plans on the base or a live branch) includes the
  parked item's plan stem does not count as "a plan naming #N" and makes the
  state `STUCK`, with the line text `PARKED #<n> STUCK — cycle: <plan> needs <stem>`.
  Notified once, like STUCK today.
- `.agents/harness/selftest/dispatch-park.sh` — a case: parked item plan
  `a` blocks on #N; plan `b` has `issue: N`, `needs: a`. Dispatch prints the
  cycle line immediately (park younger than JOHARNESS_DEFECT_FIX_HOURS). The
  case must fail on the unfixed `joharness.sh`.
- `.agents/docs/orchestrated.md` — the PARKED/RESUME/RECHECK paragraph: one
  sentence for the cycle STUCK.
- `.agents/docs/plans.md` — under `issue`: a plan whose `needs:` includes an
  item parked on #N must not take `issue: N`; it names the issue in prose.

## Assumptions

- A1: `named` counts any plan whose `issue:` lists #N, cycle or not — evidence: `joharness.sh:plan_names_issue` and the `named=1` assignments before `DS_NAMED` — confidence: high
- A2: the report's second candidate (clerk rule) is documentation only; no lint is added — evidence: issue #820 candidate 2 — confidence: medium
- A3: `needs:` is readable from git with `gr_field needs` on `<ref>:docs/plans/<stem>.md` — evidence: `gr_field issue` use in `plan_names_issue` — confidence: medium

## Out of scope

- A `ci` lint rejecting the shape: needs parked-state data `ci` does not have.
- Changing STUCK's 72 h knob or RESUME/RECHECK semantics for acyclic parks.
- The report's other observation (clerk not re-reading post-verdict comments): unmeasured, dropped by the reporter.
- Any `.github`, `joharness.conf` or `.claude/settings.json` edit.

## Acceptance

- `./joharness.sh selftest` (or `.agents/harness/selftest.sh` as the repo runs it) — 0 failed, including the new cycle case.
- The new case run against `git stash`-ed `joharness.sh` — fails (test fails without the fix).
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed.
- SHIPS: in a consumer after sync, `./joharness.sh dispatch` on a parked item whose only naming plan `needs:` it prints `PARKED #<n> STUCK — cycle:` (the consumer-side check; the selftest case is the same fixture).

## Where to look

- `joharness.sh:plan_names_issue` — the "names #N" reader to extend.
- `joharness.sh:own_defect_park` — sibling check on the same park; model for reading both refs.
- `joharness.sh:dispatch_age_text` — formatting of the STUCK line near `PARKED #${dn} STUCK`.
- `.agents/harness/selftest/dispatch-park.sh` — fixtures `dfcommit` and the plan helper.
- `.agents/docs/orchestrated.md` — "a fix whose `needs:` waits on a held row stays held: STUCK tells the human".

## Traps

- `joharness.sh` is protocol code, not a core path; never edit `joharness.conf`, `.github`, `.claude/settings.json`.
- Unreadable plan reads must fail closed: `DS_NAMED` stays `?`, never `0` (existing contract).
- Cycle detection must terminate on `needs:` loops (visited set).
- Other plans touching `joharness.sh` park code: none known; re-check `./joharness.sh who` before building.
