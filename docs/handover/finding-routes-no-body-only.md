---
workstream: finding-routes-no-body-only
status: in-progress
branch: finding-routes-no-body-only
pr: none
plan: finding-routes-no-body-only
issue: 826
session: https://claude.ai/code/session_01J1YMK3XGFKK58uBEeaMk9U
agent: opus
updated: 2026-12-04
next: Re-run selftest and ci on the committed build, spawn verifier at opus, then finish, PR (Refs #826), merge; after merge sync to chrsctl/gx as its own PR (maintainer's order)
---

## Goal

Maintainer: "we don't want to lose anything". A leftover must end in an
issue or a plan, never only in a pull request body. Maintainer then ordered,
in this session: fold issue #826's open points into the plan, build it here,
use opus.

## Decisions

- Built in the session that wrote the plan, on the maintainer's order; tier raised sonnet → opus on the same order (escalation, never a downgrade). The session runs at fable: every edit to non-plan files is an opus worker's, this session manages.

- Issue #826's eight points folded into this plan on the maintainer's order, though curate would propose a split; `issue: 826` so the pull request closes it.
- Points with no mechanical gate (other roles' bodies, closed-issue routes, unrun checks, human flags, tooling notes) are text in `.agents/docs/leftover.md` plus one Loop line: git holds no pull request body.
- Sightings count is 3, hardcoded in text: a knob would add a core-adjacent conf surface for a number nobody has measured.
- A1–A8 of the plan: confirmed — the worker opened each anchor; A6/A8 byte counts re-measured (`wc -c`: manager.md 10277 after, AGENTS.md 7018, clerk.md 15810).
- No glossary row: the `Not this` column bans phrases, and every ban that would separate the two meanings of `leftover` hits wording dispatch already prints; a row banning an unused phrase would only red a later writer.
- `fr_cites_ledger` requires a blob, not any object: `cat-file -e` passes a directory, so `ledger docs` would route.
- Fails without the fix, measured by the worker 2026-12-04 with the base's joharness.sh swapped in: `4625 passed, 18 failed`, among them routesbody r1, r2, r3, r4, r11, r13, r15; with the build: `4643 passed, 0 failed, 1 skipped`.

## Rejected

- Fast lane: five paths, bound is three.

## Review

- r1: plan-checker round 3 (plan-checker): manager.md pointer form, Goal vs #826 scope, kept needle, workaround-as-fix rule, `leftover` term clash, seven not four base-fail cases, failure shapes (fixed in docs/plans/finding-routes-no-body-only.md)
- r2: SHIPS acceptance item is not runnable in this checkout (plan-checker) (no change: plans.md, Does this plan reach consumers, requires a consumer-side check; the sync to the consumer runs it)

## Blockers

None.

## Where to look

- `docs/plans/finding-routes-no-body-only.md` — the item.
