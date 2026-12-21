---
plan: clerk-verdict-per-issue
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
issue: 892
scope: .claude/commands/clerk.md, shared:.agents/harness/selftest/reading-budget.sh, shared:.agents/harness/selftest/orchestrated.sh
---

## Goal

A clerk took an issue into its batch, gave it no verdict because the plan was
more work than it wanted, and ended with a `clerk-noop` record (issue 892,
finding 1). The clerk command says one verdict per issue, but nothing makes
the clerk check that before it ends the pass. A counted issue must end the
pass with its verdict.

## Scope

- `.claude/commands/clerk.md` — §4, ahead of both routes (pull request and
  `clerk-noop` push): name each issue counted toward the batch with its
  verdict. One without = decide it first; the size of its plan, the curate
  step or the verifier is no reason. Cannot (a read or a tool failed) =
  `UNDECIDED #N: <why>` in the report, and in the pull request body when
  there is one. Both routes then go on as today: the record is still pushed
  and the pull request still merged; the issue has no verdict, so a later
  pass takes it again.
- `.agents/harness/selftest/orchestrated.sh` — one needle for that rule.
- `.agents/harness/selftest/reading-budget.sh` — raise `clerk.md`'s counted
  size if the edit passes the bound (15856 bytes; the file was 15773 on
  2026-12-21); say why in the comment above it.

## Assumptions

- A1: no rule in §4 checks the batch for verdicts before the no-op push —
  evidence: `.claude/commands/clerk.md:## 4. Pull request` — confidence: high
- A2: no script can check it, since `./joharness.sh role clerk` and `clerk`
  read git only — evidence: `joharness.sh:reads no GitHub` — confidence: high

## Out of scope

- A mechanical red in `joharness.sh`.
- The uncounted-skip rule in §2: it already says what issue 892 asks.
- Documenting the environment override of `JOHARNESS_CLERK_BATCH`:
  `.agents/docs/orchestrated.md` already states it for every knob.
- A second-clerk notice: §1 already reports `TWIN: deferred`.

## Issue remainder

- Batch size: whether `JOHARNESS_CLERK_BATCH`'s default of 3 stays, rises, or
  `--ordered` takes its own size. The maintainer's number; asked on issue 892.

## Acceptance

- `grep -c 'UNDECIDED' .claude/commands/clerk.md` — 1 or more.
- The new selftest needle fails on the unchanged `clerk.md` and passes after
  the edit.
- Consumer check (SHIPS): in a consumer synced to the merged head,
  `./joharness.sh ci` — `ci: pass`, and `grep -c 'UNDECIDED'
  .claude/commands/clerk.md` — 1 or more.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.

## Where to look

- `.claude/commands/clerk.md:## 4. Pull request` — both routes start here.
- `.claude/commands/clerk.md:ONE verdict` — the rule it enforces.
- `.agents/harness/selftest/reading-budget.sh:rb_bound clerk.md` — the bound.

## Traps

- `successor-cover-wake` and `keeper-update-failed` also edit
  `.agents/harness/selftest/orchestrated.sh`; all three may edit
  `reading-budget.sh`.
