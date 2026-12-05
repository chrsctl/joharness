---
workstream: finish-attached
status: in-progress
branch: claude/ecstatic-bohr-zzl782
pr: none
plan: fast
issue: none
session: https://claude.ai/code/session_01J1YMK44L3AsshwjeyqW8Xy
agent: haiku
updated: 2026-12-05
next: Run ci and verify, verifier at haiku, then open the PR
---

## Goal

A human, on the chrsctl/gx manager go-meta-oom-bound: "The finish run is not
attached to this session" — the second session to wait on a `finish` the
session did not own. Make the harness say how a long run is attached.

## Decisions

- Wording, not code: the rule already said "background command"; the
  manager read it as shell `&`. Name the tool's background task and the
  three detaching forms. A pid on finish's `running` line (so a stale
  output file is told from a live run) needs a selftest file too, past the
  fast lane's 3 paths: left for a plan.

## Review

- r1: edge review clean (no change)

## Blockers

None.

## Where to look

- `.agents/docs/manager-reference.md` § Waiting on finish — the rule and its why.
