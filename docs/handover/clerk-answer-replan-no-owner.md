---
workstream: clerk-answer-replan-no-owner
status: in-progress
branch: claude/clerk-answer-replan-no-owner
pr: none
plan: clerk-answer-replan-no-owner
issue: none
session: https://claude.ai/code/session_01J1YMK3a9tceN16DNHuKMxG
agent: opus
updated: 2026-12-04
next: ci green, verifier at opus on the diff, then retire and PR
---

## Goal

Settle `docs/research/clerk-answer-replan-no-owner.md`: does any role own a
maintainer's answer whose work rewrites other plans, and graduate the answer.

## Decisions

- Gap GROUNDED from canonical text alone: clerk.md § Never bars editing
  plans it did not write and spawning; manager.md § R edits `scope:` lines
  only, on OVERLAP-BOUND; plans.md "Stale plan" (fix or delete via small PR)
  names no role. gx transcripts/issue #2401 are outside this session's
  GitHub scope: those claims stay UNVERIFIED and the answer rests on none.
- Owner: the clerk writes ONE plan whose code is the plan edits (scope
  names the target plan files, anchors them, A1 = no branch claims a
  target); its manager builds it. Uses only paths that exist: clerk writes
  plans, managers build scope. No new manager kind, no spawn.
- clerk § Never wins over Loop step 2 for the clerk: stated in clerk.md.
- One pass per session stated in clerk §0 (second GO = second pass).
- Amended answers: the plan carries the option as §2 reads it; footed or
  relayed amendments add nothing.

## Rejected

- New `/manager replan <issue>` kind: needs orchestrator spawn table,
  dispatch reading answered HOLDS — code and three docs for what an
  ordinary plan already carries (manager, tier, review, claim).
- Widening § R: the surveyor is sonnet and scope-only by design; widening
  it moves design work under a mechanical tier.
- Code guard in `role clerk` refusing a second GO: the guard cannot tell
  one session from the next; the text rule plus the next pass reading the
  answer covers it.

## Review

- r1: edge review: budget bound forced moving tool-behaviour text out of clerk.md §1 and §2 (fixed: cycle sentence compressed, label why-sentence dropped)

## Blockers

None.

## Where to look

- `docs/research/clerk-answer-replan-no-owner.md` — the item.
