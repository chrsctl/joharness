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

- Needles mutation-checked 2026-12-22 (scratchpad script, each sentence deleted in turn, only its own case failed): `FAIL § Label at merge: git log finds the relay commit`; `FAIL § Label at merge: a relayed yes to a freeze releases nothing`; `FAIL § Question: a relayed answer is released as answered: relayed:`; `FAIL § Question: the relayed comment never carries a secret`; `FAIL § Question: a nudge with no relay commit is no answer`; `FAIL § Question: a relay before a re-block on that question is spent`; `FAIL § Label at merge: the block's next: repeats the question`; `FAIL orchestrated.md: Release names the relayed answered: form`.

## Review

## Blockers

None.
