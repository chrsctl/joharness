---
plan: retire-outcome-merge-ref
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
issue: 975
scope: shared:joharness.sh, shared:.agents/harness/selftest/retire-outcome.sh
---

## Goal

The repair `retire_outcome_hint` prescribes (a later empty commit carrying
`Outcome:`) must pass the GitHub `lint` job as it passes locally. A
`pull_request` run checks out `refs/pull/N/merge`, whose first parent is the
base, so `lint_retire_outcome`'s `rev-list --first-parent --no-merges
<delete>..HEAD` sees no branch commit and reds a repaired head (issue #975,
PR #974: head `3b4a5f77` into base `98bd36d6`, range empty; ending at the
head it prints 4 commits).

## Scope

- `joharness.sh` — `lint_retire_outcome`: pick the branch's tip before the
  walk. `HEAD` is detached (`git symbolic-ref -q HEAD` fails) AND has two
  parents AND `HEAD^1` is an ancestor of the base ref (`$over`) AND `HEAD^2`
  is not: the tip is `HEAD^2`. Otherwise the tip is `HEAD`. Walk `--first-parent --no-merges <delete>..<tip>`. Keep the comment
  above the loop true.
- `.agents/harness/selftest/retire-outcome.sh` — cases: (a) a branch with a
  trailer-less delete and an empty repair commit, checked at a detached
  `--no-ff` merge of that branch into `main` (the pull request merge ref
  shape), is green; (b) the same shape with no repair is still red; (c) a
  branch cut from `main` with no commit of its own, on which a `--no-ff`
  merge of a side branch brings a trailer-less delete and an empty repair,
  checked while ON the branch, is red. Add three plan stems (`p26 p27 p28`) to
  the fixture's setup loop, one per case: all of p1 to p25 are used. Leave the
  scratch repository checked out on a branch for later cases.

## Assumptions

- A1: a `pull_request` run checks out the merge ref — evidence:
  `.github/workflows/ci.yml` uses `actions/checkout@v4` with no `ref:`, and
  issue #975's log line `ca9274f4 Merge 3b4a5f77 into 98bd36d6` — confidence:
  high
- A2: an ordinary catch-up merge of the base into a branch is not mistaken for
  a merge ref, its `HEAD^1` being a branch commit the base does not hold —
  evidence: git parent order; case 15 and case 21 of the selftest —
  confidence: high
- A3: parents alone cannot tell a merge ref from a branch with no own commit
  that merged a side branch; the detached `HEAD` can, a session working on a
  branch — evidence: verifier reproduction on the plan's pull request —
  confidence: medium (refute by reading what `actions/checkout` leaves checked
  out on a `pull_request` run)

## Out of scope

- Other `--first-parent` readers in `joharness.sh`. Not named by the issue.
- `.github/workflows/ci.yml`: a core path, and the fix is in the lint.
- A pull request whose base is not `main`: its merge ref stays as today.
- Letting a side branch's or a base commit's trailer stand in (cases 15, 21).

## Acceptance

- New case (a) FAILS with the old `lint_retire_outcome` and passes with the
  new; cases (b) and (c) pass.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed, cases
  12 to 24 of `retire-outcome.sh` unchanged and green.
- SHIPS: in a consumer after sync, `./joharness.sh ci` — `ci: pass`.

## Escape

Entry, Gate, Route: answer in the pull request body, each with its command
(`.agents/docs/plans.md`, Shape).

## Where to look

- `joharness.sh:lint_retire_outcome` — the walk.
- `joharness.sh:retire_outcome_hint` — the repair it prescribes.
- `.agents/harness/selftest/retire-outcome.sh:roo_case` — the fixture.

## Traps

- A test for a fix must FAIL without it.
- `joharness.sh` is also in the scope of `run-check-report-no-pipe` and other
  queued plans: a reconcile merge is expected.
