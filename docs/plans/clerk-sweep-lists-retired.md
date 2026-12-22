---
plan: clerk-sweep-lists-retired
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
issue: 934
scope: shared:joharness.sh, shared:.agents/docs/clerk-sweep.md, shared:.claude/commands/clerk.md, shared:.agents/harness/selftest/clerk.sh, shared:.agents/harness/selftest/reading-budget.sh
---

## Goal

Issue 934: `./joharness.sh clerk sweep` must list every issue whose plan has
retired and that no live plan still names, and listing more must not close
unfinished work. Today a stale plan copy on any unmerged branch hides an issue,
and git's history simplification drops some deletions.

## Scope

- `joharness.sh:clerk_sweep`:
  - The skip list: every `issue:` in `docs/plans/` on the base branch, plus,
    for each unmerged remote branch, only plan files that branch ADDED since
    its merge base whose stem the base branch never deleted (a real re-plan in
    flight). A copy inherited from the base hides nothing. An unreadable branch
    stays a `?` row.
  - The deletion walk gets `--full-history`. A deletion reached twice stays one
    row (`cmd_clerk` already keeps the newest merge per issue).
  - `clerk_issue_nums` keeps its `all` meaning for `planned` and `claimed`.
- `.agents/docs/clerk-sweep.md`, landing in the SAME pull request:
  - Before closing, read the retiring pull request's body and the issue's
    comments for `not done:` lines, and the retired plan's
    `## Issue remainder` (`git show <commit>^:docs/plans/<stem>.md`). A part
    with no route of its own (an open issue, a live plan) = leave the issue
    open and comment which part. A read that fails = leave it.
  - A `defect:` whose body opens `blocking:` is swept like any other when the
    tip of EVERY branch those `blocking:` lines name is on `origin/main`
    (`git merge-base --is-ancestor origin/<branch> origin/main`). A branch that
    does not resolve, or is not merged = skip it as today.
  - Intersect the listing with the open issues (one `list_issues` read) before
    reading any issue; keep the other skips.
- `.claude/commands/clerk.md` — one clause: the plan pull request body carries
  `sweep: <N> open, <M> closed` (`sweep: not run: <why>`); a pass with no pull
  request puts that line in its report.
- `.agents/harness/selftest/clerk.sh` — the tests under Acceptance.

## Assumptions

- A1: the skip list reads every unmerged branch — evidence:
  `joharness.sh:clerk_issue_nums docs/plans all` inside `clerk_sweep` —
  confidence: high
- A2: on this repository 8 retired-plan issues are hidden only by branch copies
  (#535 #687 #729 #825 #837 #872 #874 #876) — evidence: 2026-12-22 at
  43c48ab3, `issue:` numbers on unmerged branches, minus those on `origin/main`,
  intersected with `-issue:` lines of deleted plans — confidence: high
- A3: history simplification drops deletions — evidence: same day and head,
  `git log --no-merges --diff-filter=D --name-only --format= origin/main --
  'docs/plans/*.md'` prints 341 paths, 424 with `--full-history` — confidence:
  high

## Out of scope

- Deleting or pruning branches.
- Closing anything from `joharness.sh`: harness commands call no GitHub API.
- The issue's gx numbers and why gx passes skipped the sweep: not checked, and
  nothing here rests on them.
- Changing when the clerk itself may close a `blocking:` defect (DOES NOT HOLD,
  DUPLICATE). Only the sweep's skip changes.

## Acceptance

- Selftest: a retired plan whose file survives on a stale unmerged branch is
  listed.
- Selftest: a deletion that `git log` shows only with `--full-history` is
  listed. The fixture asserts that first, so the case cannot pass vacuously.
- Selftest: an issue a live base-branch plan names is not listed; nor is one
  named by a new plan that only an unmerged branch added.
- The first two print `FAIL` with `joharness.sh` put back to `origin/main`.
- `./joharness.sh clerk sweep` on this repository lists `#535` and `#876`
  (absent before the edit), unless a live plan names them by then.
- `grep -c 'not done:' .agents/docs/clerk-sweep.md` — 1 or more (0 before).
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.
- Consumer check (SHIPS): in a consumer synced to the merged head,
  `./joharness.sh clerk sweep` exits 0 and `./joharness.sh ci` — `ci: pass`.

## Where to look

- `joharness.sh:clerk_sweep`
- `joharness.sh:clerk_issue_nums`
- `.agents/docs/clerk-sweep.md:STILL RED`
- `.agents/harness/selftest/clerk.sh:sweep-done` — the fixtures.

## Traps

- The sweep and its closing rule ship together: a wider list with the old rule
  closes partly built issues.
- `clerk-twin-ends-itself`, `clerk-twin-by-issue` and
  `clerk-unique-branch-name` edit the same files.
- Byte bounds (`.agents/harness/selftest/reading-budget.sh:rb_bound`): trim
  `clerk.md` first.
