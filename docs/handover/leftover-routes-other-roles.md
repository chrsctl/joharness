---
workstream: leftover-routes-other-roles
status: in-progress
branch: leftover-routes-other-roles-r2
pr: none
plan: leftover-routes-other-roles
issue: 825
session: https://claude.ai/code/session_01J1YMK5dT8BKxwSYeLztRPB
agent: sonnet
updated: 2026-12-04
next: Add the two text rules to manager-reference.md § Lead, run ci and verify, open PR
---

## Goal

Two text rules in `manager-reference.md` § Lead (plan #825, option 1).

## Decisions

- A1: confirmed — `finding-routes-no-body-only` retired on main (dd83c928), its gate text is in § Lead.
- A2: confirmed — see plan; clerk/retro own `needs:` edits.
- A3: confirmed — rule stays in manager-reference.md.

## Review

- r1: rule 2 omitted the `ledger <path>` route (verifier) (fixed in .agents/docs/manager-reference.md)
- r2: rule 1's issue vs leftover.md's one-issue-per-kind route unclear (verifier) (wontfix: leftover.md is outside the plan's scope; rule 1 says open issue naming plan and correction, per maintainer's #825 answer; not done, #825)
- r3: a non-`needs:` correction has only the clerk as owner (verifier) (no change: the clerk is a named owner; the plan text says clerk, or retro for a repair)
- r4: "the rule above" ambiguous (verifier) (fixed in .agents/docs/manager-reference.md)

## Blockers

None.

## Where to look

- `.agents/docs/manager-reference.md:## Lead`
