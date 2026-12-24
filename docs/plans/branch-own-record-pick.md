---
plan: branch-own-record-pick
urgency: normal
agent: opus
effort: high
needs: repass-after-main-merge
requirement: none
serves: all
issue: 1046, 1071
scope: shared:joharness.sh, shared:.agents/harness/selftest/review.sh, .agents/harness/selftest/feedback.sh
---

## Goal

`review` and `feedback` must read the branch's own workstream record, not
another file that sorts before it (issue 1046).

## Scope

- `joharness.sh:fb_workstream_at` (made by plan `repass-after-main-merge`) —
  pick the record by ownership, not by sort order. Keep its two lists and their
  order (`own`, the first-parent line, before `any`). In each,
  one the branch added goes before one it only edited (its own line: one its
  line added, one it edited that the range added, one it edited); then the file
  written last; then name order (two files written in one commit). "Added" =
  the file's first event in the range is an add, never "absent at the merge
  base": that base moves once main retires the file. "Written last" = the later
  line of the function's topological graph, never a date. So a renamed file's
  new name beats its old name, before and after the retire commit.
- `joharness.sh:review_repass_owed` — its `git log -S` walk for the fix commit
  must reach the picked file's old names: every record the branch's line added
  (none = the range), and every one its line deleted in a commit that kept the
  picked file. The finding's very line is searched in every record of the
  range too; the older write counts. A merge base too old only widens the pass, one too new hides the
  fix.
- `.agents/harness/selftest/review.sh` — the `review` cases under Acceptance.
- `.agents/harness/selftest/feedback.sh` — the `feedback` case.

## Assumptions

- A1: a branch renames `own.md` to `zown.md` and adds the pass line in the
  rename commit: `review` prints `verifier re-pass owed: r1` — evidence:
  scratch repo, `JOHARNESS_REVIEW=on ./joharness.sh review` on origin/main
  1aba2732 and on claude/repass-after-main-merge f5ec3aa1 (2026-12-24) —
  confidence: high
- A2: a branch with its own `own.md` (pass line present) that also edits an
  inherited `aother.md` holding an unpassed `r9`: `review` prints
  `re-pass owed: r9` — evidence: same repo, same two refs — confidence: high

## Out of scope

- An inherited record the branch puts under a new name: it counts as added,
  filed as #1077. So are two records of the branch's own, only the
  last read, and a rename pulled from a clone.
- A file or a `## Review` change made only in a merge commit: plan
  `merge-commit-finding-reads`.
- `lint_ws_content`, `lint_ws_in_diff`, `fin_own_ws`: the finding lints read
  every file, not one pick.

## Acceptance

- New selftest case: the A1 shape — no `re-pass owed` line. FAILS without the
  fix.
- New selftest case: the A1 shape, then `zown.md` retired — no `re-pass owed`
  line. FAILS without the fix.
- New selftest case: the A2 shape — no `re-pass owed` line. FAILS without the
  fix.
- New selftest case: a branch that only edits an inherited record holding a
  `(verifier) ... (fixed)` line still prints `verifier re-pass owed`. Green today; a guard.
- New selftest case: the record renamed to a name that sorts first, no pass
  line — `merge base` is the parent of the fix. FAILS without the fix.
- New selftest cases, the same `merge base`: the rename done as a copy (reworded
  or not), then a delete; as a delete, then an add; beside a dropped record;
  rewording the finding.
- New selftest cases, the branch's own record still read: main retires the
  inherited record the branch edited, stacked too; the branch deletes and
  restores it; a merged side's record is edited last; the record was first
  written in a merge commit.
- New selftest cases, `merge base` the parent of the fix: a record taken over by
  a merge and renamed before or after it; an inherited record fixed, then
  renamed.
- New selftest case: `own.md` holds `r1 (fixed)` from commit F, then is
  renamed to `zown.md` with no pass line — the debt is printed and its `merge
  base` is the parent of F. Green today; guards the pick change.
- New selftest case: a stacked head (`GITHUB_BASE_REF` = the lower branch) with
  its own passed record merges a `main` that brought `aother.md` (unpassed
  `r9`), then edits `aother.md` — no `re-pass owed` line. FAILS without the
  fix.
- New selftest case: `feedback` on the A2 shape, merged, reports the findings
  of `own.md`, not those of `aother.md`. FAILS without the fix.
- A pass line in a fixture reads `- rN: (verifier) pass over <range>: <k>
  findings (no change)`; other wording leaves the debt standing.
- The cases plan `repass-after-main-merge` added stay green.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships to consumers.

## Escape

- Entry, Gate, Route: answer in the pull request body, each with its command.

## Where to look

- `joharness.sh:fb_workstream` — every reader of the pick goes through it or
  `fb_workstream_at`.
- `.agents/harness/selftest/review.sh:write_ws` — fixture helper.

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
- Plans `repass-after-main-merge` and `merge-commit-finding-reads` edit the
  same function and suite; the first lands before this one.
