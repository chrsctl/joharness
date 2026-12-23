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
next: ci, verify, verifier review, retire, PR, finish
---

## Goal

Audit check C2 must not call a sound test a `CONCERN` when the case guards a
defect the same branch added and then fixed (issue #966, plan
`audit-c2-own-defect`).

## Decisions

- A1: confirmed — `c2-run.sh` prints `code from:` = P and builds `nofix` from it.
- A2: confirmed — `c2-run.sh retire-outcome-trailer-paragraph` (2026-12-23): both case 11 rows `PASS PASS new`, FLIP 2; ledger row says CONCERN.
- A3: confirmed — `wc -c` 7172, bound 6668 + tenth = 7334.
- Search also runs at `${retire}^` and must count there: a mistyped text reads 0 everywhere and would exempt anything. Tightens the plan's wording, loosens nothing.

## Review

## Blockers

None.

## Where to look

- `.claude/commands/retro-audit.md` — §3, C2, and the read fence at the top.
- `.agents/scripts/c2-run.sh` — `code from:`, the `nofix` tree.
