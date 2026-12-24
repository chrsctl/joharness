---
workstream: printf-grep-q-harness-scripts
status: in-progress
branch: printf-grep-q-harness-scripts
pr: none
plan: printf-grep-q-harness-scripts
issue: none
session: https://claude.ai/code/session_01J1YMK3NcMD8XQPEeuL5S8o
agent: sonnet
updated: 2026-12-24
next: verify, review, retire, PR, merge
---

## Goal

A match must never read as "not found" in the harness scripts either (plan
printf-grep-q-harness-scripts).

## Decisions

- A1: confirmed — `set -o pipefail; l=$(seq 1 100000); printf '%s\n' "$l" | grep -qxF 1; echo $?` printed 141 (2026-12-24).
- A2: confirmed — new finder over the origin/main files lists 1 site in handover-context.sh, 3 in handover-guard.sh and sites in the three topics only.
- Finder is a small shell reader in awk, not a wider regex: the listed shapes need quote and group state.
- Finder reports a file it cannot read to the end, so a derail is not a silent pass.

## Rejected

## Review

## Blockers

None.

## Where to look

- `.agents/harness/selftest/printf-grep-q.sh:printf_grep_q_sites` — the finder.
