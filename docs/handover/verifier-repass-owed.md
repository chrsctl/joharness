---
workstream: verifier-repass-owed
status: in-progress
branch: verifier-repass-owed
pr: none
plan: verifier-repass-owed
issue: 874
session: https://claude.ai/code/session_01J1YMK3Dyw9pzGzyBhpYVy7
agent: sonnet
updated: 2026-12-06
next: Implement review_repass_owed in joharness.sh, selftest cases, docs lines; then verify and finish
---

## Goal

Plan `docs/plans/verifier-repass-owed.md`: a `(verifier)` finding fixed owes one re-pass; make `review`/`ci` surface it.

## Decisions

- Doing the build myself, not via workers: four small files that overlap.

## Review

- r1: (verifier) pass over origin/main..609dce62: 6 findings (no change)
- r2: (verifier) a pass line written beside its findings clears the debt (fixed: agent-selection.md says the pass line is written after the fixes it covers)
- r3: (verifier) pass-line match was substring, so quoted or tagged text mis-clears (fixed: anchored at bullet start; selftest case added)
- r4: (verifier) sha picks the recording commit, not the fix commit, and searches all of docs/handover (wontfix: over-wide base is conservative; one workstream file per branch)
- r5: (verifier) manager.md trims beyond the §4 line, some drop words (wontfix: needed to stay under the byte bound; no rule changed)
- r6: (verifier) double call with gate off; fb_workstream reads one file (wontfix: cheap; plan names fb_workstream)
- r7: (verifier) weak off-case assertion, no wontfix case (no change)
- r8: (verifier) pass over 609dce62..d8cbfa01: 0 findings (no change)

## Blockers

None.

## Where to look

- `joharness.sh:review_report`, `fb_workstream`, `fb_marker`.
