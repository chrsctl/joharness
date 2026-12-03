---
workstream: clerk-withdrawn-plan-noop-order
status: in-progress
branch: manager-clerk-noop-order
pr: none
plan: clerk-withdrawn-plan-noop-order
issue: none
session: https://claude.ai/code/session_01J1YMK5oRuAtbw5r2DAaM2W
agent: sonnet
updated: 2026-12-03
next: Add the push-order rule to clerk.md §4, graduate, delete research file, finish
---

## Goal

Settle docs/research/clerk-withdrawn-plan-noop-order.md and graduate the answer.

## Decisions

- Option 1 (order rule in clerk.md §4), not option 2: `clerk_walk` ending on "any no-op record newer than the branch's cut" would end a live clerk whenever an older pass's record landed after its cut; selftest clerk.sh (i) pins "record before tip still holds".

## Review

- r1: clerk.md over its byte bound by 181; addition shortened (fixed)

## Blockers

None.

## Where to look

- `.claude/commands/clerk.md` §4; `joharness.sh:clerk_walk`
