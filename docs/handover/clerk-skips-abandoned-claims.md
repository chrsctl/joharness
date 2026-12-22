---
workstream: clerk-skips-abandoned-claims
status: in-progress
branch: claude/clerk-skips-abandoned-claims
pr: none
plan: fast
issue: none
session: https://claude.ai/code/session_01J1YMK6P9g8LjP6pTs2eyNz
agent: opus
updated: 2026-12-22
next: Run ci, verify and the haiku verifier, then finish
---

## Goal

The human's "Just fix", on: should an abandoned branch keep hiding its issue
from the clerk? `./joharness.sh clerk` lists a workstream file's `issue:` as
`claimed` whatever its status; `status: abandoned` releases a claim
(handover.md), so it must release the issue too.

## Decisions

- Only `status: abandoned` releases. `blocked` and `in-progress` keep the issue
  at any age: a blocked branch may be waiting for a human.
- `clerk.md` left alone: it takes the command's list, and the command prints
  the definition. The third path goes to the queued plan `direct-build-says-so`,
  which said abandoned claims list.

## Review

- r1: (verifier) a body `status: abandoned` with no frontmatter status released the claim (fixed: status read inside the frontmatter only; selftest case #18)
- r2: (verifier) `status: Abandoned` does not release (no change: the vocabulary is lowercase, and it fails safe)
- r3: (verifier) plan wording read as if no dead claim is ever released (fixed: "died without releasing")
- r4: (verifier) re-pass: a `---` below line 1 opened a frontmatter, so a file without one released its claim (fixed: line numbers, `---` on line 1 only; selftest case #19)
- r5: (verifier) re-pass: `--- ` with a trailing space closed the frontmatter, gr_fields says no (fixed: exact `---`)
