---
plan: audit-c2-own-defect
urgency: normal
agent: sonnet
effort: medium
needs: none
requirement: none
issue: 966
scope: .claude/commands/retro-audit.md
---

## Goal

Audit check C2 must not call a sound test a `CONCERN`. It compares each new
case with the code from before the branch. A case guarding a defect that the
same branch added and then fixed cannot fail there, so it reads PASS/PASS
whether or not it fails without the fix.

## Scope

- `.claude/commands/retro-audit.md` §3, C2: a `(fixed)` `## Review` row whose
  defect the branch itself added (the code before the branch lacks the thing
  that was wrong) makes its PASS/PASS case no `CONCERN`. The auditor shows the
  lack with a read at the runner's `code from:` commit, and the ledger note
  cites the row. Lack not shown = the rule as it is today. A PASS/PASS case for
  what the Goal names stays a `CONCERN`.

## Assumptions

- A1: C2 compares with the code from before the branch — evidence: `.agents/scripts/c2-run.sh` (`code from:`, the `nofix` tree) — confidence: high
- A2: the case was reported once — evidence: `docs/conduct-log.md`, row `retire-outcome-trailer-paragraph`: case 11 `PASS PASS new`, verdict `CONCERN`; its `## Review` r1 fixed advice the same branch added (`git show '47af123e^:docs/handover/retire-outcome-trailer-paragraph.md'`) — confidence: high
- A3: the file is 7172 bytes and its bound is 7334 — evidence: `wc -c .claude/commands/retro-audit.md`, `.agents/harness/selftest/reading-budget.sh:rb_bound` (6668 plus a tenth; clerk, 2026-12-23) — confidence: high

## Out of scope

- Running a case against the pre-fix commit: `c2-run.sh` stays as it is.
- Editing the `docs/conduct-log.md` or `docs/retro-log.md` rows: a ledger is a record.
- Raising the reading bound.

## Acceptance

- `grep -c 'branch itself added' .claude/commands/retro-audit.md` — `1` or more, in §3 C2.
- `wc -c < .claude/commands/retro-audit.md` — 7334 or less.
- `./joharness.sh ci` — `ci: pass`.
- A consumer's check: `./joharness.sh ci` in a synced consumer is `ci: pass`.

## Issue remainder

- Point 1 of #966 (auto mode's classifier denied a manager's merge of its own pull request): whether a permission rule is added in `.claude/settings.json` is a human's decision, asked on the issue.

## Where to look

- `.claude/commands/retro-audit.md` — §3, C2.
- `.agents/scripts/c2-run.sh` — what `without` is measured against.

## Traps

- Never skip or weaken a test to get green.
- The file is near its bound: shorten words before adding lines.
