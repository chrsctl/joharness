---
plan: planned-skips-abandoned-branches
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
issue: 976
scope: shared:joharness.sh, shared:.agents/harness/selftest/clerk.sh, shared:.claude/commands/clerk.md
---

## Goal

`./joharness.sh clerk` lists an issue as `planned` when its only plan sits on
a stale, never-merged clerk branch, so every later clerk pass skips the issue
(issue #976). `clerk sweep` already stops counting abandoned branches (#961);
`planned` must use the same definition.

## Scope

- `joharness.sh` — `clerk_issue_nums`: for directory `docs/plans` with scope
  `all` only, leave out every unmerged branch that is abandoned as
  `clerk_replan_nums` defines it: its `clerk_walk` row reads `abandoned`, or
  `clerk_claims_abandoned <base commit> <branch commit>` returns 0. A
  `clerk_walk` row `unreadable`, or return 2 from `clerk_claims_abandoned`,
  prints `?` (the list is UNREADABLE). One shared helper for both readers,
  not a second copy of the definition. `clerk_claims_abandoned` takes a
  commit, `clerk_walk` rows name a branch: `for-each-ref` here already reads
  both `%(objectname)` and `%(refname)`. The loop today drops a second ref
  at the same commit before anything else: a commit stays in the list when
  ANY ref holding it is not abandoned.
- `joharness.sh` — `cmd_clerk`: the explanation line under `planned   :` says
  abandoned branches are left out. Comments above `clerk_issue_nums` stay true.
- `.claude/commands/clerk.md` §2, the `planned` skip bullet: add that an
  abandoned branch does not count (`.agents/docs/clerk-sweep.md` defines it).
- `.agents/harness/selftest/clerk.sh`, section `PLANNED and CLAIMED`: each
  case adds a branch from `main` with one plan, asserts the `planned   :`
  line, then deletes the branch (remote and local) so later asserts are
  unchanged. (a) `clerk-92-old`, tip dated `2026-01-01T05:10:00Z`, issue 77:
  absent; present with `JOHARNESS_CLERK_STALE_HOURS=0`. (b) a non-clerk
  branch whose only workstream file says `status: abandoned`, issue 78:
  absent. (c) the same with a second workstream file `in-progress`, issue 79:
  present.

## Assumptions

- A1: `planned` reads every unmerged branch with no abandonment filter —
  evidence: `joharness.sh:clerk_issue_nums`, the `--no-merged` loop;
  `joharness.sh:cmd_clerk` — confidence: high
- A2: a clerk pull request left open past `JOHARNESS_CLERK_STALE_HOURS` may
  get its issue planned a second time; that is intended, `clerk_walk` already
  holds such a branch to hold nothing, and `clerk.md` §4 deletes the
  duplicate plan after a merge of `origin/main` — evidence: comment above
  `joharness.sh:clerk_walk` — confidence: medium

## Out of scope

- `claimed   :` (`docs/handover`): not named by the issue.
- Scope `base`: the base branch is never abandoned.
- A live branch carrying a stale inherited copy of a retired plan: a different
  cause, not named by the issue.
- `dispatch_branch_plans` and `dispatch_defect_state`: their own readers.
- The abandonment definition itself, and `clerk_sweep`'s result.

## Acceptance

- Cases (a) and (b) FAIL with the old `clerk_issue_nums` and pass with the
  new; case (c) passes.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed, the
  sweep cases of `clerk.sh` unchanged and green.
- SHIPS: in a consumer after sync, `./joharness.sh clerk` — the `planned   :`
  line prints, not UNREADABLE.

## Escape

Entry, Gate, Route: answer in the pull request body, each with its command
(`.agents/docs/plans.md`, Shape).

## Where to look

- `joharness.sh:clerk_issue_nums` — the reader to filter.
- `joharness.sh:clerk_replan_nums` — the definition to share.
- `joharness.sh:clerk_park_early` — second caller of the filtered read.
- `.agents/harness/selftest/clerk.sh` — `clerk_replan_branch` shows the shapes.

## Traps

- A test for a fix must FAIL without it.
- A list that could not be read is `?`, never an empty list.
- `joharness.sh` is also in the scope of `run-check-report-no-pipe`,
  `retire-outcome-merge-ref` and other queued plans: a reconcile merge is
  expected.
