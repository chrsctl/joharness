---
plan: planned-skips-abandoned-branches
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
issue: 976
scope: shared:joharness.sh, shared:.agents/harness/selftest/clerk.sh, shared:.claude/commands/clerk.md, shared:.agents/docs/plans.md, shared:.agents/docs/orchestrated.md, shared:.agents/harness/selftest/dispatch-park.sh
---

## Goal

`./joharness.sh clerk` lists an issue as `planned` when its only plan sits on
a stale, never-merged clerk branch, so every later clerk pass skips the issue
(issue #976). `clerk sweep` already stops counting abandoned branches (#961);
`planned` must use the same definition, and the two other clerk rules that
would still drop the re-plan must let it through.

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
  ANY ref holding it is not abandoned. Call `clerk_claims_abandoned` only for
  a ref that adds or modifies a `docs/plans/*.md` file since its merge base,
  as `clerk_replan_nums` does.
- `joharness.sh` — `cmd_clerk`: the explanation line under `planned   :` says
  abandoned branches are left out. Comments above `clerk_issue_nums` stay true.
- `.claude/commands/clerk.md` §2, the `planned` skip bullet: an abandoned
  branch does not count (`.agents/docs/clerk-sweep.md` defines it); "an open
  clerk pull request included" holds only until its branch is abandoned.
- `.claude/commands/clerk.md` §2, the newest-verdict skip bullet, add one
  exception: a `clerk: HOLDS` or `clerk: NARROWER` verdict does not skip its
  issue when `git log --oneline origin/main -- docs/plans/<stem>.md` (the
  stem it names) prints nothing AND `./joharness.sh clerk` does not list the
  issue as `planned`. A `human-review` label still skips.
- `.claude/commands/clerk.md` §4, "Search unmerged clerk branches for a plan
  on the same failure": abandoned branches aside.
- `.agents/docs/plans.md`, What identifies a plan, the "Before filing a plan"
  bullet: a plan found only on an abandoned branch is not found.
- `.agents/docs/orchestrated.md`, the `JOHARNESS_DEFECT_CLERK_HOURS` row:
  "(base or any unmerged branch)" leaves abandoned branches out.
- `.agents/harness/selftest/clerk.sh`, section `PLANNED and CLAIMED`: each
  case adds a branch from `main` with one plan, asserts the `planned   :`
  line, then deletes the branch (remote and local) so later asserts are
  unchanged. `clerk_replan_branch` is defined later in the file: copy its
  shape, do not call it. (a) `clerk-92-old`, tip dated `2026-01-01T05:10:00Z`, issue 77:
  absent; present with `JOHARNESS_CLERK_STALE_HOURS=0`. (b) a non-clerk
  branch whose only workstream file says `status: abandoned`, issue 78:
  absent. (c) the same with a second workstream file `in-progress`, issue 79:
  present. (d) case (a)'s commit also pushed as branch `zz-live`: 77 present.
  (e) case (b) with its workstream file's blob moved out of `.git/objects`
  (as the `clerk-claim-obj` case does), then restored: the line reads
  `planned   : UNREADABLE`.
- `.agents/harness/selftest/dispatch-park.sh` — one case: a manager parked on
  `defect: #<N>:` past `JOHARNESS_DEFECT_CLERK_HOURS`, the only plan naming N
  on a stale clerk branch: the clerk is due early.

## Assumptions

- A1: `planned` reads every unmerged branch with no abandonment filter —
  evidence: `joharness.sh:clerk_issue_nums`, the `--no-merged` loop;
  `joharness.sh:cmd_clerk` — confidence: high
- A2: a clerk pull request left open past `JOHARNESS_CLERK_STALE_HOURS` may
  get its issue planned a second time; that is intended, `clerk_walk` already
  holds such a branch to hold nothing — evidence: comment above
  `joharness.sh:clerk_walk` — confidence: medium
- A3: that pull request's `clerk: HOLDS` comment would skip the issue on its
  own — evidence: `.claude/commands/clerk.md` §2, the newest-verdict bullet;
  §3, comments posted after the pull request opens — confidence: high

## Out of scope

- `claimed   :` (`docs/handover`): not named by the issue.
- Scope `base`: the base branch is never abandoned.
- A live branch carrying a stale inherited copy of a retired plan: a different
  cause, not named by the issue.
- `dispatch_branch_plans` and `dispatch_defect_state`: their own readers.
  `dispatch_defect_state` may still count a live branch row the clerk trigger
  does not; unchanged here.
- The abandonment definition itself, and `clerk_sweep`'s result.

## Acceptance

- Cases (a), (b), (e) and the `dispatch-park.sh` case FAIL with the old
  `clerk_issue_nums` and pass with the new; cases (c) and (d) pass.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed, the
  sweep cases of `clerk.sh` unchanged and green.
- SHIPS: in a consumer after sync, `./joharness.sh clerk` — the explanation
  line under `planned   :` contains `abandoned`.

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
