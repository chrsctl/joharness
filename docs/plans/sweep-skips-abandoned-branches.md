---
plan: sweep-skips-abandoned-branches
urgency: normal
agent: sonnet
effort: high
needs: none
requirement: none
issue: 961
scope: shared:joharness.sh, shared:.agents/harness/selftest/clerk.sh, shared:.agents/docs/clerk-sweep.md
---

## Goal

`./joharness.sh clerk sweep` must list the issue of a retired plan even when
an abandoned branch still adds a plan naming it. Branches are deleted only by
a human, so today such an issue stays hidden and open.

## Scope

- `joharness.sh:clerk_replan_nums` — skip a branch that is abandoned by a
  definition the harness already has, and no other:
  1. a `clerk-<digit>…` branch that `joharness.sh:clerk_walk` reads
     `abandoned` (tip older than `JOHARNESS_CLERK_STALE_HOURS`);
  2. a branch whose own workstream files (added or modified since its merge
     base) all say `status: abandoned`. One live claim = still counted. No
     workstream file = still counted.
- `.agents/harness/selftest/clerk.sh` — beside the sweep cases: each of the two
  abandoned shapes above IS listed; a fresh `clerk-` branch and a branch with
  an `in-progress` claim, each adding such a plan, are NOT listed. The
  existing `clerk-9-follow` case commits dated 2026-02-06, so it reads
  abandoned and would be listed: give that fixture commit a fresh date, which
  makes it the fresh-`clerk-` case. Its assertion stays.
- `.agents/docs/clerk-sweep.md` — say in the "No row" sentence that an
  abandoned branch does not count. Under "Before closing" add: an open pull
  request that adds a plan naming the issue = leave the issue open.

## Assumptions

- A1: every unmerged remote branch counts today, live or not — evidence: `joharness.sh:clerk_replan_nums`, its `for-each-ref --no-merged` — confidence: high
- A2: a stale clerk branch "holds nothing" already — evidence: the comment above `joharness.sh:clerk_walk` — confidence: high
- A3: a stale clerk branch whose pull request is still open gets listed, and nothing in the doc today stops the close (a footed `clerk:` comment is no citation) — evidence: `.agents/docs/clerk-sweep.md`; the comment above `joharness.sh:clerk_walk` names that state — confidence: high; the doc line in Scope covers it

## Out of scope

- Any age rule for a branch that is neither shape above.
- Deleting branches.
- `planned` and `claimed` in `./joharness.sh clerk`: unchanged.

## Acceptance

- The two "listed" cases FAIL with the `joharness.sh` change reverted and pass
  with it; the two "not listed" cases pass both ways.
- `./joharness.sh ci` — `ci: pass`; `./joharness.sh verify` — 0 failed.
- A consumer's check: `./joharness.sh clerk sweep` in a synced consumer prints
  rows or nothing, not a lone `?`.

## Where to look

- `joharness.sh:clerk_replan_nums` — the walk to narrow.
- `joharness.sh:clerk_issue_nums` — how `status: abandoned` is read from frontmatter today.
- `.agents/harness/selftest/clerk.sh:clerk-9-follow` and `sweep-fold` — plans added on unmerged branches, the fixtures to copy.

## Traps

- Does a branch own a file? Diff against the merge base, never read the tree.
- A git read that fails stays a lone `?`, never "abandoned".
- Never skip or weaken a test to get green.
- `docs/plans/release-done-pipe.md`, `docs/plans/serves-read-no-pipe.md`,
  `docs/plans/blocked-question-has-an-item.md` and
  `docs/plans/human-stop-keeps-fleet-off.md` also edit `joharness.sh`: a
  reconcile is expected.
