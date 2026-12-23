---
workstream: orchestrator-reroot-at-cap
status: in-progress
branch: claude/gifted-clarke-7g3f69
pr: none
plan: orchestrator-reroot-at-cap
issue: 867
session: https://claude.ai/code/session_01J1YMK3RBsvtQ7iBDeSGvBF
agent: sonnet
updated: 2026-12-23
next: Run ci and the verifier, answer findings, then retire and open the pull request
---

## Goal

At the lineage cap an orchestrator keeps running in one session for good. Hand
over through the keeper instead.

## Decisions

- The maintainer replaced #867's option 1 on 2026-12-23, in this session, and
  ordered the build here; recorded on #867 and,
  as ordered, in `docs/decisions/2026-12-23-orchestrator-lineage-cap.md`.
- A fallback wake, armed before the retitle, answers option 2's risk (keeper
  spawn refused, fleet stops): nobody has to measure the classifier first, the
  hand-over measures it each time and takes the title back.
- One try per session (`rerooted=`): each failed try costs a pass interval.

## Rejected

- Probing the keeper's spawn beforehand: a probe is itself an orchestrator.

## Review

- r0: no pass yet (no change)

## Blockers

None.

## Where to look

- `.agents/docs/orchestrator-reference.md:## RETIRE` — step 1 is the cap.
