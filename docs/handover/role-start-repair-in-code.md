---
workstream: role-start-repair-in-code
status: in-progress
branch: manager/role-start-repair-in-code
pr: none
plan: role-start-repair-in-code
issue: none
session: https://claude.ai/code/session_01J1YMK6oFGCsyrryMUim8Ws
agent: sonnet
updated: 2026-12-04
next: Read verifier result, record in ## Review, retire commit, PR, finish, merge
---

## Goal

Plan docs/plans/role-start-repair-in-code.md: the code repairs start-state facts itself.

## Decisions

- A1: confirmed — cmd_authority has no fetch (read above).
- A2: confirmed — cmd_role unshallows only on UNVERIFIED + "shallow clone".

## Review

- r1: clean pass, no defect found; its ci/verify/selftest claims were unrun, so I ran them: ci pass, verify 0 failed, all new cases fail on origin/main code (verifier) (no change)

## Blockers

None.

## Where to look

- `joharness.sh:cmd_authority`, `joharness.sh:cmd_role`
