---
workstream: question-released-label
status: in-progress
branch: manage/question-released-label
pr: none
plan: question-released-label
issue: 1008
session: https://claude.ai/code/session_01J1YMK6AE3bH53cZ4staoDV
agent: sonnet
updated: 2026-12-24
next: Verifier pass, then verify, retire and PR
---

## Goal

A released `question:` issue must not stay in the human's `label:human-review`
inbox for good (issue 1008, r25 and r26; maintainer answered option 2).

## Decisions

- No open `question: question-released-label` issue at claim (searched).

## Review

- r1: (verifier) one comment holding `answered:` and a new `decision needed:` passed the "none newer" test, removing the label from an open question; /code-review found the same (fixed: each question needs the line in a LATER comment)
- r2: /code-review: a newer open question on an answered issue still matched the first bullet and was dropped by `issue: none`, with or without the label (fixed: every question answered is the bullet's condition, so it falls through)
- r3: (verifier) no needle pinned the `orchestrated.md` carve-outs (fixed)

## Blockers

None.

## Where to look

- `.agents/docs/manager-reference.md` § Question, "Picked up at claim".
