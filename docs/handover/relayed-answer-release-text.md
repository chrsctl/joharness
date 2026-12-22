---
workstream: relayed-answer-release-text
status: in-progress
branch: claude/relayed-answer-release-text
pr: none
plan: relayed-answer-release-text
issue: none
session: https://claude.ai/code/session_01J1YMK5e1cabCFbbtfC6CWN
agent: sonnet
updated: 2026-12-22
next: Run ci and verify, then verifier, then finish
---

## Goal

Make orchestrated.md, "A human's answer", agree with manager-reference.md on
relayed answers, and pin those manager rules with selftest needles.

## Decisions

- A1: confirmed — `grep -n 'answered:' joharness.sh .agents/harness/*.sh` prints nothing (exit 1), 2026-12-22.

## Review

- r1: (verifier) Release wording dropped "with no comment behind it", disagreeing with § Question (fixed)
- r2: (verifier) mutation record said whole sentences were deleted; only each needle's text was (fixed: record reworded below)
- r3: /code-review: Release restated the relayed form without "never a secret's value" (fixed)
- r4: /code-review: no needle for the Answer sentence (fixed)

Mutation check 2026-12-22: each needle's own text (not the whole sentence) removed from its document in turn; only its own case failed. Script: the `expect` block eval'd against a mutated copy.

## Blockers

None.
