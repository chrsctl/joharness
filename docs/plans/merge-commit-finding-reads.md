---
plan: merge-commit-finding-reads
urgency: normal
agent: opus
effort: high
needs: repass-after-main-merge
requirement: none
serves: all
issue: 1040
scope: shared:joharness.sh, shared:.agents/harness/selftest/review.sh
---

## Goal

A workstream file first added in a merge commit is the branch's own: the
verifier-tag gate and the re-pass must read it (issue 1040, points r3 and r5).

## Scope

- `joharness.sh:lint_ws_in_diff` — also list a file new against every parent of
  a merge commit; not one a merge of the base brought.
- `joharness.sh:fb_workstream_at` — both its lists of candidate files, the same
  way (`fb_last_write` already reads a merge commit's version).
- `joharness.sh:review_repass_owed` — its `git log -S` walk shows no merge
  diffs: a fix recorded in a merge commit is not found. The printed merge base
  is then the branch's base, too old; or, with the file retired and restored
  later, the retire commit, which hides the fix from the re-pass. The walk
  finds a fix in any merge commit, one to an existing file too.
- All three walks and `joharness.sh:fin_own_ws` ask with `-c`, not
  `--diff-merges=combined`, which an older git refuses (comment on issue 1040).
- `.agents/harness/selftest/review.sh` — the cases under Acceptance.

## Assumptions

- A1: such a file, `status: review`, `- r1: x (no change)`: `review` prints
  `none tagged (verifier) — inherited from origin/main` — evidence: scratch
  repo, origin/main f20826b4 and branch manage/finding-lints-three-holes
  4d8f5595 (2026-12-24) — confidence: high
- A2: such a file with `(verifier) ... (fixed)` owes no re-pass; added in an
  ordinary commit it does — evidence: same repo — confidence: high
- A3: `log --merges --diff-merges=combined --diff-filter=A` lists the add —
  evidence: `joharness.sh:fin_own_ws` (merged as f332ebd0) — confidence: high

## Out of scope

- WHICH of several files is the branch's own: plan `branch-own-record-pick`.
- `lint_ws_content`'s reads.

## Acceptance

- New selftest case: the A1 shape — output holds `none of them tagged
  (verifier), and this is the edge`. FAILS without the fix.
- New selftest case: the A2 shape — output holds `verifier re-pass owed: r1`.
  FAILS without the fix.
- Every A2 case: an ordinary commit on the branch BEFORE the merge, so that the
  merge's first parent is not the branch's base.
- New selftest case: the A2 shape, then the file retired in an ordinary
  commit — the printed `merge base` is the merge commit's first parent, not the
  branch's base. FAILS with only `fb_workstream_at` fixed.
- New selftest case: that shape, the file then restored in an ordinary commit —
  the same `merge base`, not the retire commit. FAILS without the fix.
- New selftest case: a file a merge of `main` brought stays `inherited`, and a
  fix in it owes no re-pass. Green today. The first guards the tag gate's list,
  fails as `none of them tagged`; the second is a plain regression check, since
  `fb_last_write` drops main's version whatever the list holds.
- New selftest case: the merge that adds the file also brings a side branch's
  record sorting before it — the added file is read. FAILS without the
  first-parent list.
- New selftest case: a git that refuses `--diff-merges=` reads the same.
- New selftest case: a fix written to an existing file only in a merge commit —
  the `merge base` is that commit's first parent. FAILS without the fix.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships to consumers.

## Where to look

- `joharness.sh:lint_ws_in_diff`, `joharness.sh:fb_workstream_at`,
  `joharness.sh:review_repass_owed`, `joharness.sh:fin_own_ws`.
- `.agents/harness/selftest/review.sh:write_ws` — fixture helper.

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
- `git log --format=%H -c` also prints a merge's patch
  after the hash: add `--name-only`, and read the first line only.
- Queued `branch-own-record-pick` edits the same lists and the same walk: the
  later one to merge reconciles.
- A merge of `main` into a stacked head brings files that are not the head's.
