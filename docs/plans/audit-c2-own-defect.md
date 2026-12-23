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
  defect the branch itself added (the code from before the branch lacks the
  thing that was wrong) makes its PASS/PASS case exempt. An exempt case counts
  neither for nor against: the other cases decide `FINE` or `CONCERN`. The only
  new case exempt and the runner says `NO FLIP` = `N/A`, never `CONCERN`. The
  ledger note cites the row. Lack not shown = the rule as it is today. A
  PASS/PASS case for what the Goal names stays a `CONCERN`.
- Same file, the read fence ("What you read, and NOTHING else" and "Never read
  a diff body"): one bounded exception, a text search for that one thing at the
  runner's `code from:` commit (`git grep -c '<text>' <commit> -- <path>`), a
  count only, no code body.
- The file is near its bound: trim its own words anywhere to fit.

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
- `grep -c 'code from:' .claude/commands/retro-audit.md` — `1` or more: the read exception.
- The pull request body applies the new text to `retire-outcome-trailer-paragraph`
  and quotes the search and the verdict it gives for case 11: not `CONCERN`.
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
- Loosen nothing else in C2: an unshown lack stays a `CONCERN`.
