---
workstream: upstream-report-files-issue
status: in-progress
branch: claude/upstream-report-files-issue
pr: none
plan: upstream-report-files-issue
issue: 900
session: https://claude.ai/code/session_01J1YMK4cPMProkxVBW1UQmK
agent: sonnet
updated: 2026-12-22
next: Verify, review, verifier pass, then finish
---

## Goal

Plan `docs/plans/upstream-report-files-issue.md` (issue 900): upstream-report
files ONE issue on the canonical instead of a report pull request.

## Decisions

- A1: confirmed — `.claude/commands/clerk.md` skips "a pull request (the issues API lists them too)".
- A2: confirmed — clerk.md AUTHOR GATE takes only write/maintain/admin authors; § 2 says so.
- A3: confirmed — `gh api .../pulls/{889,890,891,893} --jq .merged` printed true, 2026-12-22.

## Rejected

## Review

- r1: (verifier) one finding already open on canonical could stop the whole report, losing the new ones; /code-review found the same (fixed)
- r2: (verifier) `## Never` "more than one issue" forbade the `leftover:` issue `leftover.md` asks of this role; /code-review found the same (fixed)
- r3: (verifier) pass over bf0e9196..4f54b7d5: 2 findings (no change)
- r4: (verifier) the upstream.sh needles stay green if the r1/r2 wording is reverted (wontfix: both fixes are instruction wording; a needle would pin the sentence, not what a reporter does)
- r5: (verifier) pass over 4f54b7d5..292089ef: 1 findings (no change)

## Blockers

None.

## Where to look

- `.claude/commands/upstream-report.md:## 2. One pull request`
