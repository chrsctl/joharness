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
next: Plan-checker on the extended plan, then spawn the opus worker (joharness.sh + selftests), then the docs worker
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

## Rejected

- Fast lane: five paths, bound is three.

## Review

- r0: none yet (no change)

## Blockers

None.

## Where to look

- `docs/plans/finding-routes-no-body-only.md` — the item.
