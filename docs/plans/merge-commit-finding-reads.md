---
plan: merge-commit-finding-reads
urgency: normal
agent: sonnet
effort: high
needs: finding-lints-three-holes, repass-after-main-merge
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
- `joharness.sh:fb_workstream` — the same for the file's last version.
- `.agents/harness/selftest/review.sh` — the cases under Acceptance.

## Assumptions

- A1: such a file, `status: review`, `- r1: x (no change)`: `review` prints
  `none tagged (verifier) — inherited from origin/main` — evidence: scratch
  repo, origin/main f20826b4 and branch manage/finding-lints-three-holes
  4d8f5595 (2026-12-24) — confidence: high
- A2: such a file with `(verifier) ... (fixed)` owes no re-pass; added in an
  ordinary commit it does — evidence: same repo — confidence: high
- A3: `log --merges --diff-merges=combined --diff-filter=A` lists the add —
  evidence: `joharness.sh:fin_own_ws` once `finding-lints-three-holes` merges —
  confidence: medium

## Out of scope

- A `## Review` change made only in a merge commit to an existing file, and a
  git without `--diff-merges=combined`: comments on issue 1040 outside its body.
- `lint_ws_content`'s reads.

## Acceptance

- New selftest case: the A1 shape — output holds `none of them tagged
  (verifier), and this is the edge`. FAILS without the fix.
- New selftest case: the A2 shape — output holds `verifier re-pass owed: r1`.
  FAILS without the fix.
- New selftest case: a file a merge of `main` brought stays `inherited`.
- `./joharness.sh ci` — `ci: pass`.
- `./joharness.sh verify` — 0 failed. `joharness.sh` ships to consumers.

## Where to look

- `joharness.sh:lint_ws_in_diff`, `joharness.sh:fb_workstream`,
  `joharness.sh:fin_own_ws`.
- `.agents/harness/selftest/review.sh:write_ws` — fixture helper.

## Traps

- A test for a fix must FAIL without it.
- NEVER skip, disable or quarantine a test to get green.
- A merge of `main` into a stacked head brings files that are not the head's.
