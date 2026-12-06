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

Empty until the first finding.

## Blockers

None.

## Where to look

- `joharness.sh:review_report`, `fb_workstream`, `fb_marker`.
