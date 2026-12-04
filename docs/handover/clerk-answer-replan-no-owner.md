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
next: ci, second verifier round on the fixes, then retire and PR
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

- r1: edge review: budget bound forced moving tool-behaviour text out of clerk.md §1 and §2 (fixed: cycle sentence compressed, label why-sentence dropped; it lives in orchestrated.md A human's answer)
- r2: (verifier) spawn prompt carried the research node's path beyond the allowed fields (no change: a location, no explanation; verifier judged the diff without it)
- r3: (verifier) a target plan the answer deletes stays dispatchable beside the replan plan; reproduced both in wave 1 (fixed: clerk adds the replan stem to each target's `needs:`, carve-out in § Never; manager blocks `conflict:` on a refuted A1)
- r4: (verifier) manager.md:10, manager.md § R heading and orchestrated.md role table forbid a manager opening other plans (fixed: manager reads other plans its scope names; § R renamed "rescopes"; role table row names the case)
- r5: (verifier) §1 compression dropped the default merge subject the cycle reader greps (fixed: §4 merge line names the default title and why)
- r6: (verifier) "One GO a session" collides with the twin check's GO (fixed: "One prelude GO a session")
- r7: (verifier) design reasons live only in the workstream file, lost at retire (fixed: orchestrated.md A human's answer, "An answer whose work edits other plans")
- r8: (verifier) round 2 spawn prompt carried the checkout path and head (no change: location only, judged without it)
- r9: (verifier) deleting a target releases plans whose `needs:` name it (fixed: orchestrated.md rule puts those plans in the replan plan's scope)
- r10: (verifier) a `needs:` edit cannot hold a target already claimed (fixed: rule states the race, replan manager blocks `conflict:`, target's manager keeps its delete per manager.md §4)
- r11: (verifier) clerk.md §4 "adds docs/plans/*.md and nothing else" contradicts the `needs:` edit (fixed: "touches docs/plans/*.md only (edits: §3's)")
- r12: (verifier) § Never carve-out let any `needs:` edit through (fixed: bound to §3's `issue:` and `needs:` edits)
- r13: (verifier) gx #2401 account stated as fact in permanent text though unverified here (fixed: attributed to the consumer's node, marked not re-read)
- r14: (verifier) "default title" read beside the scout PR title; A1 lacked evidence/confidence form; diff touches manager.md beyond `graduates:` (fixed: "merge commit subject"; A1 rule moved to orchestrated.md as a described assumption, the plan writes it in plans.md form; wontfix for manager.md: the node's own Graduates-to names manager.md as a landing, and the owner chosen needs it)

## Blockers

None.

## Where to look

- `docs/research/clerk-answer-replan-no-owner.md` — the item.
