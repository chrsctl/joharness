---
workstream: selftest-fixture-failure-reds
status: in-progress
branch: claude/selftest-fixture-failure-reds
pr: none
plan: selftest-fixture-failure-reds
issue: 1002
session: https://claude.ai/code/session_01J1YMK3fhGL4M4dGwEG7qqC
agent: opus
updated: 2026-12-23
next: Measure both gate candidates over the unchanged suite, record counts in Decisions, then build the winner
---

## Goal

A selftest fixture command that fails outside `expect` / `refute` must turn
the run red (issue 1002).

## Decisions

## Rejected

## Review

## Blockers

None.

## Where to look

- `.agents/harness/selftest.sh:selftest_unit` — sources each topic; the gate's place.
