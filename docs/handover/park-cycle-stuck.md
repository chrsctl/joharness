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
next: Record plan-checker findings, run selftest/ci/verify, prove the new case red on the base joharness.sh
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

## Review

## Blockers

None.

## Where to look

- `joharness.sh:dispatch_defect_state` — where `DS_NAMED` is set.
