---
workstream: conflict-markers
status: in-progress
branch: conflict-markers
pr: none
plan: ci-passes-committed-conflict-markers
issue: none
session: https://claude.ai/code/session_01J1YMK3zFiyE2L85wtxsjsa
agent: sonnet
updated: 2026-12-21
next: Run ci and verify, review, verifier, retire, PR, merge
---

## Goal

Settle research `ci-passes-committed-conflict-markers`: does `ci` pass a commit
whose plan frontmatter carries committed conflict markers.

## Decisions

- Question settled: yes, `ci` passes it. Probe B re-run on a canonical clone (base c6bc6c50, `successor-cover-wake` `needs:` conflicted, committed): `./joharness.sh ci` printed `ci: pass`. Probe A (extra need names no file, HEAD side): red on graph lint. Same need on the base side: `ci: pass`. So the first value wins.
- Check not built here: a research diff writes no code (`.agents/docs/research.md`). Plan `frontmatter-conflict-markers-red` carries it.
- Plan scopes frontmatter, not whole files: node bodies may quote markers.

## Rejected

## Review

## Blockers

None.

## Where to look

- `joharness.sh:lint_graph` — reads plan frontmatter.
