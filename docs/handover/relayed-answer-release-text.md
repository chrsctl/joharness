---
workstream: relayed-answer-release-text
status: review
branch: claude/relayed-answer-release-text
pr: none
plan: relayed-answer-release-text
issue: none
session: https://claude.ai/code/session_01J1YMK5e1cabCFbbtfC6CWN
agent: sonnet
updated: 2026-12-22
next: Retire, open the pull request, merge
---

## Goal

Make orchestrated.md, "A human's answer", agree with manager-reference.md on
relayed answers, and pin those manager rules with selftest needles.

## Decisions

- A1: confirmed — `grep -n 'answered:' joharness.sh .agents/harness/*.sh` prints nothing (exit 1), 2026-12-22.

Mutation check 2026-12-22 (`python3 -I mut3.py`, scratchpad: each needle's whole sentence, for `git log` its line, cut from a copy of its document, the nine cases eval'd against it):

    `FAIL § Label at merge: git log finds the relay commit`
    `FAIL § Label at merge: a relayed yes to a freeze releases nothing`
    `FAIL § Question: a relayed answer is released as answered: relayed:` + `FAIL § Question: the relayed comment never carries a secret` (one sentence holds both)
    `FAIL § Question: a nudge with no relay commit is no answer`
    `FAIL § Question: a relay before a re-block on that question is spent`
    `FAIL § Label at merge: the block's next: repeats the question`
    `FAIL orchestrated.md: Release names the relayed answered: form`
    `FAIL orchestrated.md: a relay commit counts as an answer too`

## Review

- r1: (verifier) Release wording dropped "with no comment behind it", disagreeing with § Question (fixed)
- r2: (verifier) mutation record said whole sentences were deleted; only each needle's text was (fixed: record reworded below)
- r3: /code-review: Release restated the relayed form without "never a secret's value" (fixed)
- r4: /code-review: no needle for the Answer sentence (fixed)
- r5: (verifier) the record quoted no failing lines and deleted needles, not sentences (fixed: below)
- r6: (verifier) pass over c6023407..31553144: 1 finding, r5 (no change)

## Blockers

None.
