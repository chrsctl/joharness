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
- r6: (verifier) pass over f33808b9..daf294e7: 2 findings (no change)
- r4: (verifier) "each `decision needed:` comment" counted a stranger's or unfooted one, sending an answered issue to "block on it" (fixed: footed, by write access)
- r5: (verifier) "act on that answer" had no single antecedent with two answers, and "(released, never closed)" read as about the comment (fixed: reworded)
- r8: (verifier) pass over daf294e7..ae6d28c0: 1 finding (no change)
- r7: (verifier) an issue with no counting question passed "each has a line" over the empty set, so a hand hold on a `question:` issue could be lifted (fixed: it needs a question)
- r9: (verifier) pass over ae6d28c0..98c18b3c: 0 findings on the diff; the spawn prompts carried "(review the commits after it)" beside the listed fields (no change)

## Blockers

None.

## Where to look

- `.agents/docs/manager-reference.md` § Question, "Picked up at claim".
