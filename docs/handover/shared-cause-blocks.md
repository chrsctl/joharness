---
workstream: shared-cause-blocks
status: in-progress
branch: claude/research-shared-cause-blocks
pr: none
plan: shared-cause-blocks-one-release
issue: none
session: https://claude.ai/code/session_01J1YMK5jehW7FzTgG3HJra4
agent: opus
updated: 2026-12-21
next: Re-run the research file's canonical reads on origin/main, record the answer, graduate it to orchestrator-reference.md
---

## Goal

Settle `docs/research/shared-cause-blocks-one-release.md`: does dispatch or the
relay treat N blocks with one external cause as one block?

## Decisions

- Answer: no as reported, with one correction. Dispatch does group by cause
  where git can settle it (`PARKED #<n>`, the `wait on a human merge` line);
  the node's "no awk keyed on next: precedes it" missed that. An outside cause
  has no such trace, and `credentials:` is outside `RELEASE:`.
- One typed answer covers sibling rows: graduated into § Relay. Facts only,
  never a choice; human-typed gate unchanged.
- Dispatch line keyed on the reason word, not a host: plan
  `blocked-reason-line`.

## Rejected

- Manager cites a sibling's open question instead of posting its own: it reads
  no other branch, and its own item would carry nothing to answer or release.
- Orchestrator curls the cause before relaying: the manager re-runs the failed
  command anyway; a wrong relay costs one wake.
- A GitHub answer covering siblings: each label needs its own answer to come
  off (orchestrated.md, Release).

## Review

## Blockers

None.

## Where to look

- `joharness.sh` dispatch verdict ("manager(s) blocked") and needs-edge scan
- `.agents/docs/orchestrator-reference.md` § Relay
