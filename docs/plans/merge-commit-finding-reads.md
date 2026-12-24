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
  later, the retire commit, which hides the fix from the re-pass.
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

- A `## Review` change made only in a merge commit to an existing file, and a
  git without `--diff-merges=combined`: comments on issue 1040 outside its
  body, not built here. The pull request says `Refs #1040`, so #1040 keeps them.
- `lint_ws_content`'s reads.

## Acceptance

- New selftest case: the A1 shape — output holds `none of them tagged
  (verifier), and this is the edge`. FAILS without the fix.
- New selftest case: the A2 shape — output holds `verifier re-pass owed: r1`.
  FAILS without the fix.
- New selftest case: the A2 shape, then the file retired in an ordinary
  commit — the printed `merge base` is the merge commit's first parent, not the
  branch's base. FAILS with only `fb_workstream_at` fixed.
- New selftest case: that shape, the file then restored in an ordinary commit —
  the same `merge base`, not the retire commit. FAILS without the fix.
- New selftest case: a file a merge of `main` brought stays `inherited`.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships to consumers.

## Where to look

- `joharness.sh:lint_ws_in_diff`, `joharness.sh:fb_workstream_at`,
  `joharness.sh:review_repass_owed`, `joharness.sh:fin_own_ws`.
- `.agents/harness/selftest/review.sh:write_ws` — fixture helper.

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
- `git log -1 --format=%H --diff-merges=combined` also prints a merge's patch:
  `$c` turns multi-line, `git show` fails unseen, no debt is reported.
- A merge of `main` into a stacked head brings files that are not the head's.
