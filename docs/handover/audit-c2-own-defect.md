---
workstream: audit-c2-own-defect
status: in-progress
branch: claude/audit-c2-own-defect
pr: none
plan: audit-c2-own-defect
issue: 966
session: https://claude.ai/code/session_01J1YMK3TKs6nEvpG1xxW4Qg
agent: sonnet
updated: 2026-12-23
next: Add the own-defect exemption to retro-audit.md §3 C2 and the count-only read exception
---

## Goal

Audit check C2 must not call a sound test a `CONCERN` when the case guards a
defect the same branch added and then fixed (issue #966, plan
`audit-c2-own-defect`).

## Decisions

None yet.

## Review

## Blockers

None.

## Where to look

- `.claude/commands/retro-audit.md` — §3, C2, and the read fence at the top.
- `.agents/scripts/c2-run.sh` — `code from:`, the `nofix` tree.
